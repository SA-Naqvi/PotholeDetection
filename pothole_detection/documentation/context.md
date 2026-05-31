# Pothole Detection App — Project Context

## What This Is

A Flutter mobile application for real-time road pothole detection and GPS-tagged mapping. A field worker mounts their phone on a vehicle dashboard, captures images or a live camera feed, runs inference against a YOLO11n backend, and all detections are pinned to a map and stored locally in SQLite for offline access.

---

## Why It Was Built This Way

### Dark Navy + Electric Blue Theme
Chosen for field use: high contrast in outdoor/in-vehicle lighting conditions. All colors are constants in `lib/theme/colors.dart` so a single change propagates app-wide.

### flutter_map (OpenStreetMap) Instead of Google Maps
No API key required, works fully offline (tile caching), and ships with zero cost per request — critical for field deployments with unreliable data connections.

### Riverpod for State Management
`StateNotifierProvider` for complex state (anomalies list, camera, detection), `StreamProvider` for GPS, and `StateProvider` for simple UI state (tab selection, sliders). Clean separation — each provider is independently testable.

### SQLite via sqflite
All detections persist across restarts without a network connection. Three indexes (`location`, `timestamp`, `status`) keep map queries and history pagination fast even at thousands of records.

### API-First Inference with On-Device Fallback
`ApiService` posts frames to `POST /api/infer`. When the backend is unreachable it returns realistic mock data so the full UI is testable without a running server. `DetectorService` is a stub for swapping in a bundled TFLite/ONNX model later.

### go_router with StatefulShellRoute
Bottom-tab navigation with preserved scroll position per tab. The `/settings` route sits outside the shell so the back button returns to whichever tab was active.

---

## Key Design Decisions

| Decision | Alternative Considered | Reason Chosen |
|---|---|---|
| Google Fonts (Inter + Roboto Mono) | Bundled TTF assets | No binary bloat, identical visual result, auto-downloaded and cached |
| MaskCanvas custom painter | overlay_image package | Full control over bbox color, opacity, and label pills per-detection |
| `geolocator` stream (not one-shot) | Periodic Timer polling | Platform-managed battery-efficient updates; no custom polling loop |
| `image_picker` for image/video input | `camera` package only | Simpler permission flow; live stream uses `CameraPreview` directly |
| Pagination at 10 rows | Lazy ListView | Predictable memory footprint; avoids loading 1000+ rows into a widget tree |

---

## Project Constraints

- **No bundled ML model** — inference requires either the Python backend (`POST /api/infer`) or a future `.tflite` asset dropped into `assets/models/`.
- **Google Maps** — disabled; requires a paid API key. Switching is a one-line change in `ui_provider.dart`.
- **Disk space** — first Gradle build requires ~3 GB free. Run `flutter clean` if the build cache grows large.
