# Backend API Integration

## Overview

The app communicates with a Python inference server. When the server is unreachable, `ApiService` automatically returns mock detections so the UI remains fully testable.

---

## Inference Endpoint

### `POST /api/infer`

**Request** — `multipart/form-data`

| Field | Type | Example |
|---|---|---|
| `image` | File (jpg/png/webp) | captured frame |
| `confidence` | float string | `"0.25"` |
| `iou_threshold` | float string | `"0.45"` |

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
  "annotated_image_path": "/tmp/annotated_abc.jpg"
}
```

`bbox` format: `[x_center, y_center, width, height]` all normalized 0–1.  
`annotated_image_path` is optional. If provided, the app can fetch it for overlay display.

**Error response**
```json
{ "detail": "No image provided" }
```
Any non-200 status triggers `ApiException` which is caught and shown as a toast.

---

## Where to Change the Base URL

`lib/services/api_service.dart`, line 10:

```dart
static const String _baseUrl = 'http://localhost:8000';
```

For a device running on the same LAN as your PC, replace `localhost` with your PC's IP (e.g. `http://192.168.1.42:8000`).

---

## Minimal FastAPI Server (Python)

```python
# server.py
import time, random
from fastapi import FastAPI, File, UploadFile, Form
from fastapi.responses import JSONResponse

app = FastAPI()

@app.post("/api/infer")
async def infer(
    image: UploadFile = File(...),
    confidence: float = Form(0.25),
    iou_threshold: float = Form(0.45),
):
    start = time.time()
    # TODO: replace with real YOLO11n inference
    n = random.randint(1, 4)
    detections = [
        {
            "confidence": round(confidence + random.random() * (0.95 - confidence), 3),
            "area": round(1 + random.random() * 4, 2),
            "bbox": [round(random.random() * 0.6, 3) for _ in range(4)],
        }
        for _ in range(n)
    ]
    ms = int((time.time() - start) * 1000) + random.randint(30, 60)
    return JSONResponse({"detections": detections, "inference_time_ms": ms})
```

```bash
pip install fastapi uvicorn python-multipart
uvicorn server:app --host 0.0.0.0 --port 8000 --reload
```

---

## On-Device Inference (Future)

The stub in `lib/services/detector_service.dart` is the integration point.  
To wire in TFLite:

```yaml
# pubspec.yaml
dependencies:
  tflite_flutter: ^0.10.4

flutter:
  assets:
    - assets/models/yolo11n.tflite
```

```dart
// lib/services/detector_service.dart — loadModel()
import 'package:tflite_flutter/tflite_flutter.dart';

Interpreter? _interpreter;

Future<bool> loadModel({String assetPath = 'assets/models/yolo11n.tflite'}) async {
  _interpreter = await Interpreter.fromAsset(assetPath);
  _modelLoaded = true;
  return true;
}
```

Then replace `_mockResult()` in `runInference()` with actual tensor I/O.

---

## GPS Data Flow

GPS does not go to the server. It is:
1. Captured from `GpsService` (stream via `geolocator`)
2. Displayed live on the Camera screen overlay
3. Tagged onto each `Anomaly` record when "Save to History" is pressed
4. Used to place map markers in `MapScreen`

No GPS data leaves the device unless you add a sync endpoint.
