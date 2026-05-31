"""Pydantic schemas for the mobile API.

Response format is intentionally simple and matches what the Flutter app
in lib/services/api_service.dart already parses.
"""
from __future__ import annotations

from typing import Optional
from pydantic import BaseModel, Field


# ---------- /api/infer ----------

class MobileDetection(BaseModel):
    confidence: float = Field(..., description="Detection confidence 0–1")
    area: float = Field(..., description="Bounding-box area as % of frame (0–100)")
    bbox: list[float] = Field(
        ...,
        description="[cx, cy, w, h] all normalized to 0–1 relative to image size",
    )


class InferResponse(BaseModel):
    detections: list[MobileDetection]
    inference_time_ms: int
    annotated_image_path: Optional[str] = Field(
        None,
        description="Relative URL to the annotated JPEG; fetch with GET /api/files/<id>",
    )


# ---------- /api/health ----------

class HealthResponse(BaseModel):
    status: str
    device: str
    models_loaded: list[str]


# ---------- /api/models ----------

class ModelInfo(BaseModel):
    id: str
    label: str
    names: dict[str, str]
    size_mb: float
    task: Optional[str] = None


# ---------- error ----------

class ErrorResponse(BaseModel):
    error: str
    message: str
    detail: Optional[str] = None
