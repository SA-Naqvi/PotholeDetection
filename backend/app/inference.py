"""YOLO inference → mobile response format.

The Flutter app (lib/services/api_service.dart) expects:
  {
    "detections": [{"confidence": 0.92, "area": 3.2, "bbox": [cx, cy, w, h]}],
    "inference_time_ms": 42,
    "annotated_image_path": "/api/files/<id>"
  }

bbox is [cx, cy, w, h] normalized to 0–1.
area is the bounding-box area as a percentage of the full frame.
"""
from __future__ import annotations

import colorsys
import hashlib
import io
import time

import cv2
import numpy as np
from PIL import Image

from .config import settings
from .files import store
from .models import registry
from .schemas import InferResponse, MobileDetection


# ---------- image decode ----------

def _decode_image(raw: bytes) -> np.ndarray:
    """Decode uploaded bytes to a BGR ndarray. Raises ValueError on failure."""
    try:
        img = Image.open(io.BytesIO(raw))
        img.load()
    except Exception as exc:
        raise ValueError("Could not decode upload as image") from exc

    if img.mode not in ("RGB", "RGBA"):
        img = img.convert("RGB")
    arr = np.array(img.convert("RGB"))
    return cv2.cvtColor(arr, cv2.COLOR_RGB2BGR)


# ---------- annotation ----------

def _color_for_class(name: str) -> tuple[int, int, int]:
    """Stable BGR color per class name."""
    h = int(hashlib.md5(name.encode()).hexdigest(), 16)
    hue = (h % 360) / 360.0
    r, g, b = colorsys.hsv_to_rgb(hue, 0.75, 0.95)
    return (int(b * 255), int(g * 255), int(r * 255))


def _annotate(img_bgr: np.ndarray, detections: list[MobileDetection],
              names: dict[str, str], xyxy_list: list[list[float]]) -> np.ndarray:
    """Draw bounding boxes + labels onto a copy of the image."""
    out = img_bgr.copy()
    h, w = out.shape[:2]
    thick = max(2, int(round(min(h, w) / 400)))
    font = cv2.FONT_HERSHEY_SIMPLEX
    fscale = max(0.5, min(h, w) / 1200)
    fthick = max(1, int(round(fscale * 2)))

    for det, xyxy in zip(detections, xyxy_list):
        x1, y1, x2, y2 = (int(round(v)) for v in xyxy)
        # Use class name from first class id; fall back to "pothole"
        class_name = names.get("0", "pothole")
        color = _color_for_class(class_name)

        cv2.rectangle(out, (x1, y1), (x2, y2), color, thick)

        label = f"{class_name} {det.confidence:.2f}"
        (tw, th), baseline = cv2.getTextSize(label, font, fscale, fthick)
        y_top = y1 - th - baseline - 4
        if y_top < 0:
            y_top = y1 + 2
        y_bot = y_top + th + baseline + 4
        cv2.rectangle(out, (x1, y_top), (x1 + tw + 8, y_bot), color, -1)
        cv2.putText(
            out, label,
            (x1 + 4, y_bot - baseline - 2),
            font, fscale, (255, 255, 255), fthick,
            lineType=cv2.LINE_AA,
        )
    return out


# ---------- main entry point ----------

async def run_infer(
    raw: bytes,
    filename: str,
    model_id: str | None,
    conf: float,
    iou: float,
    imgsz: int,
) -> InferResponse:
    """Run YOLO inference and return a mobile-formatted response."""
    img_bgr = _decode_image(raw)
    h, w = img_bgr.shape[:2]
    frame_area = h * w

    loaded = registry.get(model_id)

    async with loaded.lock:
        t0 = time.perf_counter()
        results = loaded.yolo.predict(
            img_bgr,
            imgsz=imgsz,
            conf=conf,
            iou=iou,
            verbose=False,
            device=registry.device,
        )
        elapsed_ms = int((time.perf_counter() - t0) * 1000)

    result = results[0]
    detections: list[MobileDetection] = []
    xyxy_list: list[list[float]] = []

    if result.boxes is not None and len(result.boxes) > 0:
        xyxy_arr = result.boxes.xyxy.cpu().numpy()
        conf_arr = result.boxes.conf.cpu().numpy()

        for box, c in zip(xyxy_arr, conf_arr):
            x1, y1, x2, y2 = float(box[0]), float(box[1]), float(box[2]), float(box[3])
            bw = x2 - x1
            bh = y2 - y1
            cx = (x1 + x2) / 2.0 / w
            cy = (y1 + y2) / 2.0 / h
            bw_norm = bw / w
            bh_norm = bh / h
            area_pct = round(bw_norm * bh_norm * 100, 2)

            detections.append(
                MobileDetection(
                    confidence=round(float(c), 4),
                    area=area_pct,
                    bbox=[
                        round(cx, 4),
                        round(cy, 4),
                        round(bw_norm, 4),
                        round(bh_norm, 4),
                    ],
                )
            )
            xyxy_list.append([x1, y1, x2, y2])

    # Save annotated image and return its URL.
    annotated = _annotate(img_bgr, detections, loaded.names, xyxy_list)
    file_id, path = store.add(".jpg", "image/jpeg")
    cv2.imwrite(str(path), annotated, [cv2.IMWRITE_JPEG_QUALITY, 88])

    return InferResponse(
        detections=detections,
        inference_time_ms=elapsed_ms,
        annotated_image_path=f"/api/files/{file_id}",
    )
