"""Model registry — loads .pt checkpoints once at startup.

Mirrors the structure in Project/backend but is self-contained so
this backend can run independently.
"""
from __future__ import annotations

import asyncio
import logging
import os
import time
from pathlib import Path
from typing import Optional

import numpy as np

from .config import settings
from .schemas import ModelInfo

logger = logging.getLogger(__name__)

_LABELS = {
    "yolo11": "YOLO11 (best.pt)",
    "yolov8": "YOLOv8 (y8best.pt)",
}


class _LoadedModel:
    __slots__ = ("id", "path", "names", "size_mb", "task", "yolo", "lock")

    def __init__(self, model_id: str, path: str) -> None:
        from ultralytics import YOLO  # lazy import so tests don't need torch

        self.id = model_id
        self.path = path
        self.yolo = YOLO(path)
        raw = getattr(self.yolo, "names", {}) or {}
        self.names: dict[str, str] = {str(k): str(v) for k, v in raw.items()}
        self.size_mb = round(os.path.getsize(path) / (1024 * 1024), 1)
        self.task = getattr(self.yolo, "task", None)
        # Per-model async lock so concurrent requests don't corrupt YOLO state.
        self.lock = asyncio.Lock()


class ModelRegistry:
    def __init__(self) -> None:
        self._models: dict[str, _LoadedModel] = {}
        self.device: str = "cpu"

    def load_all(self) -> None:
        try:
            import torch
            self.device = "cuda:0" if torch.cuda.is_available() else "cpu"
        except Exception:
            self.device = "cpu"

        for model_id, path in settings.model_paths.items():
            if not Path(path).exists():
                logger.warning("Model %s not found at %s — skipping", model_id, path)
                continue
            t0 = time.time()
            logger.info("Loading %s from %s on %s", model_id, path, self.device)
            try:
                loaded = _LoadedModel(model_id, path)
                # Warm-up pass so first real request isn't slow.
                dummy = np.zeros(
                    (settings.default_imgsz, settings.default_imgsz, 3), dtype=np.uint8
                )
                loaded.yolo.predict(
                    dummy,
                    imgsz=settings.default_imgsz,
                    conf=0.99,
                    verbose=False,
                    device=self.device,
                )
                self._models[model_id] = loaded
                logger.info(
                    "Loaded %s in %.2fs  classes=%s",
                    model_id,
                    time.time() - t0,
                    loaded.names,
                )
            except Exception:
                logger.exception("Failed to load model %s", model_id)

    def list_models(self) -> list[ModelInfo]:
        return [
            ModelInfo(
                id=m.id,
                label=_LABELS.get(m.id, m.id),
                names=m.names,
                size_mb=m.size_mb,
                task=m.task,
            )
            for m in self._models.values()
        ]

    def get(self, model_id: Optional[str]) -> _LoadedModel:
        if not self._models:
            raise LookupError("No models are loaded. Check that .pt files exist.")
        if model_id is None:
            return next(iter(self._models.values()))
        if model_id not in self._models:
            raise LookupError(
                f"Unknown model_id={model_id!r}. Available: {list(self._models)}"
            )
        return self._models[model_id]

    @property
    def loaded_ids(self) -> list[str]:
        return list(self._models)


registry = ModelRegistry()
