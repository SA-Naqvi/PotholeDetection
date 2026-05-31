# Pothole Detection — Mobile Backend

FastAPI inference server for the Flutter app in `../pothole_detection/`.

## API Contract

### `POST /api/infer`

**Request** — `multipart/form-data`

| Field | Type | Default | Description |
|---|---|---|---|
| `image` | File | required | JPEG / PNG / WebP |
| `confidence` | float | 0.25 | Detection confidence threshold |
| `iou_threshold` | float | 0.45 | NMS IoU threshold |
| `model_id` | string | first loaded | `yolo11` or `yolov8` |
| `imgsz` | int | 640 | Inference image size |

**Response** — `application/json`

```json
{
  "detections": [
    {
      "confidence": 0.923,
      "area": 3.2,
      "bbox": [0.45, 0.30, 0.20, 0.15]
    }
  ],
  "inference_time_ms": 42,
  "annotated_image_path": "/api/files/abc123def456"
}
```

`bbox` = `[cx, cy, w, h]` all normalized 0–1.  
`area` = bounding-box area as % of frame.  
`annotated_image_path` = relative URL; fetch the JPEG with `GET /api/files/<id>`.

### `GET /api/health`

```json
{"status": "ok", "device": "cpu", "models_loaded": ["yolo11", "yolov8"]}
```

### `GET /api/models`

Returns metadata for each loaded model (id, label, class names, size).

### `GET /api/files/{file_id}`

Serves the annotated JPEG produced by a previous `/api/infer` call.  
Files are deleted automatically after 1 hour.

---

## Quick Start

```bash
# 1. Create a virtual environment
python -m venv .venv
.venv\Scripts\activate          # Windows
# source .venv/bin/activate     # macOS/Linux

# 2. Install dependencies
pip install -r requirements.txt

# 3. Start the server
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

The server auto-discovers the model files from:
- `./models/best.pt` and `./models/y8best.pt` (copy here for portability)
- `../../Project/backend/models/` (default repo layout — no copy needed)

To use a custom location set the env var:
```bash
MODEL_PATHS='{"yolo11": "C:/path/to/best.pt"}' uvicorn app.main:app ...
```

---

## Flutter App Configuration

In `../pothole_detection/lib/services/api_service.dart` change `_baseUrl`
to your PC's LAN IP so a physical device can reach the server:

```dart
static const String _baseUrl = 'http://192.168.1.42:8000';
```

Run `ipconfig` (Windows) or `ifconfig` (macOS/Linux) to find your IP.

---

## Environment Variables

| Variable | Default | Description |
|---|---|---|
| `MODEL_PATHS` | auto-detect | JSON `{"yolo11": "/path/best.pt"}` |
| `DEFAULT_CONF` | `0.25` | Default confidence threshold |
| `DEFAULT_IOU` | `0.45` | Default IoU threshold |
| `DEFAULT_IMGSZ` | `640` | Default inference image size |
| `MAX_IMAGE_BYTES` | `10485760` (10 MB) | Max upload size |
| `FILE_TTL_SECONDS` | `3600` | Annotated image lifetime |
| `CORS_ORIGINS` | `*` | Comma-separated allowed origins |
