"""Main inference router — /api/infer matches the Flutter ApiService contract."""
from __future__ import annotations

import logging

from fastapi import APIRouter, File, Form, HTTPException, UploadFile
from fastapi.responses import FileResponse

from ..config import settings
from ..files import store
from ..inference import run_infer
from ..schemas import InferResponse

logger = logging.getLogger(__name__)

router = APIRouter(prefix="/api", tags=["infer"])


@router.post("/infer", response_model=InferResponse)
async def infer(
    image: UploadFile = File(..., description="JPEG/PNG/WebP image"),
    model_id: str | None = Form(None, description="'yolo11' or 'yolov8'; default: first loaded"),
    confidence: float = Form(settings.default_conf, description="Detection confidence threshold"),
    iou_threshold: float = Form(settings.default_iou, description="NMS IoU threshold"),
    imgsz: int = Form(settings.default_imgsz, description="Inference image size"),
) -> InferResponse:
    raw = await image.read()
    if len(raw) == 0:
        raise HTTPException(status_code=422, detail="No image data received")
    if len(raw) > settings.max_image_bytes:
        raise HTTPException(status_code=413, detail="PAYLOAD_TOO_LARGE")

    try:
        return await run_infer(
            raw=raw,
            filename=image.filename or "upload",
            model_id=model_id,
            conf=confidence,
            iou=iou_threshold,
            imgsz=imgsz,
        )
    except LookupError as exc:
        raise HTTPException(status_code=400, detail=str(exc))
    except ValueError as exc:
        raise HTTPException(status_code=422, detail=str(exc))


@router.get("/files/{file_id}")
def get_file(file_id: str):
    """Serve an annotated image previously created by /api/infer."""
    entry = store.get(file_id)
    if entry is None:
        raise HTTPException(status_code=404, detail="FILE_NOT_FOUND")
    return FileResponse(path=str(entry.path), media_type=entry.mime)
