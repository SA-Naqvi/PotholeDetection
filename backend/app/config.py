"""Runtime configuration — all values overridable via environment variables."""
from __future__ import annotations

import json
import os
from dataclasses import dataclass, field
from pathlib import Path


def _default_model_paths() -> dict[str, str]:
    """Locate the .pt files.

    Search order:
      1. MODEL_PATHS env var (JSON string)
      2. ./models/  (local copy next to the backend folder)
      3. ../../Project/backend/models/  (sibling Project folder in this repo)
      4. ../Project/backend/models/     (one level up)
    """
    env = os.environ.get("MODEL_PATHS")
    if env:
        return json.loads(env)

    # __file__ is p3/backend/app/config.py
    here = Path(__file__).resolve().parent  # p3/backend/app/
    backend_dir = here.parent               # p3/backend/
    repo_root = backend_dir.parent.parent   # final/

    candidates = [
        backend_dir / "models",
        repo_root / "Project" / "backend" / "models",
        backend_dir.parent / "Project" / "backend" / "models",
    ]

    for base in candidates:
        best = base / "best.pt"
        y8 = base / "y8best.pt"
        if best.exists() or y8.exists():
            paths: dict[str, str] = {}
            if best.exists():
                paths["yolo11"] = str(best)
            if y8.exists():
                paths["yolov8"] = str(y8)
            if paths:
                return paths

    return {}


@dataclass(frozen=True)
class Settings:
    model_paths: dict[str, str] = field(default_factory=_default_model_paths)

    # Inference defaults
    default_imgsz: int = int(os.environ.get("DEFAULT_IMGSZ", "640"))
    default_conf: float = float(os.environ.get("DEFAULT_CONF", "0.25"))
    default_iou: float = float(os.environ.get("DEFAULT_IOU", "0.45"))

    # Upload limits
    max_image_bytes: int = int(os.environ.get("MAX_IMAGE_BYTES", str(10 * 1024 * 1024)))

    # Temp file lifetime (seconds)
    file_ttl_seconds: int = int(os.environ.get("FILE_TTL_SECONDS", "3600"))

    # CORS — "*" allows all origins so mobile devices on the LAN can connect
    cors_origins: list[str] = field(
        default_factory=lambda: [
            o.strip()
            for o in os.environ.get("CORS_ORIGINS", "*").split(",")
            if o.strip()
        ]
    )


settings = Settings()
