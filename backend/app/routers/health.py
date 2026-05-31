"""Health-check endpoint."""
from __future__ import annotations

from fastapi import APIRouter

from ..models import registry
from ..schemas import HealthResponse, ModelInfo

router = APIRouter(prefix="/api", tags=["health"])


@router.get("/health", response_model=HealthResponse)
def health() -> HealthResponse:
    return HealthResponse(
        status="ok",
        device=registry.device,
        models_loaded=registry.loaded_ids,
    )


@router.get("/models", response_model=list[ModelInfo])
def list_models() -> list[ModelInfo]:
    return registry.list_models()
