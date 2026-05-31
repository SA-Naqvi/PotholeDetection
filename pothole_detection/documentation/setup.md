# Setup & Running Guide

## Prerequisites

| Tool | Minimum Version | Check |
|---|---|---|
| Flutter SDK | 3.10.0 | `flutter --version` |
| Dart SDK | 3.0.0 | bundled with Flutter |
| Android SDK | API 21+ (Android 5.0) | Android Studio SDK Manager |
| Java / JDK | 17 | `java -version` |
| Android device or emulator | — | USB debugging enabled |

---

## One-Time Setup

### 1. Install dependencies

```bash
cd pothole_detection
flutter pub get
```

### 2. Android permissions (already configured)

The following are already in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
```

The app will request camera and location permissions at runtime on first launch.

### 3. (Optional) Connect to a backend

Edit `lib/services/api_service.dart` and change `_baseUrl`:

```dart
static const String _baseUrl = 'http://<your-server-ip>:8000';
```

If no backend is running, the app automatically returns **mock detections** so the full UI is functional.

---

## Running the App

### On a Physical Android Device

1. Enable **Developer Options** on your device  
   - Settings → About Phone → tap "Build Number" 7 times
2. Enable **USB Debugging** under Developer Options
3. Connect via USB and accept the debugging prompt
4. Verify Flutter sees the device:
   ```bash
   flutter devices
   ```
5. Run:
   ```bash
   cd pothole_detection
   flutter run
   ```

### On an Android Emulator

1. Open Android Studio → Device Manager → Start an emulator (API 28+ recommended)
2. Confirm it appears in `flutter devices`
3. Run:
   ```bash
   flutter run
   ```

### On iOS (Mac only)

```bash
cd pothole_detection/ios
pod install
cd ..
flutter run
```

Requires Xcode + a provisioning profile or physical device with developer mode enabled.

---

## Build a Release APK

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

Install on a device:
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

## Troubleshooting

| Problem | Fix |
|---|---|
| `ENOSPC: no space left on device` during build | Run `flutter clean`, then free ≥3 GB on disk |
| `No devices found` | Check USB cable, enable USB debugging, run `adb devices` |
| Map tiles not loading | Device needs internet; check firewall / proxy |
| GPS always shows "unavailable" | Grant Location permission in device Settings → App Info |
| Camera permission denied | Grant Camera permission in device Settings → App Info |
| Mock detections only | No backend running — this is expected; see backend setup below |

---

## Backend API (Optional)

The app expects a server at `http://localhost:8000` with this endpoint:

```
POST /api/infer
Content-Type: multipart/form-data

Fields:
  image           — image file (jpg/png)
  confidence      — float (0.10–0.95)
  iou_threshold   — float (0.20–0.80)

Response:
{
  "detections": [
    {
      "confidence": 0.92,
      "area": 3.2,
      "bbox": [0.45, 0.30, 0.20, 0.15]   // [cx, cy, w, h] normalized
    }
  ],
  "inference_time_ms": 42,
  "annotated_image_path": "/tmp/result.jpg"  // optional
}
```

If you have a YOLO11n model:
```bash
pip install ultralytics fastapi uvicorn python-multipart
# Then start a FastAPI server exposing /api/infer
uvicorn server:app --host 0.0.0.0 --port 8000
```

---

## Switching to On-Device Inference

1. Add your `.tflite` model to `assets/models/yolo11n.tflite`
2. Declare it in `pubspec.yaml`:
   ```yaml
   flutter:
     assets:
       - assets/models/yolo11n.tflite
   ```
3. Add `tflite_flutter: ^0.10.4` to `pubspec.yaml`
4. Replace the stub body of `DetectorService.loadModel()` and `runInference()` in `lib/services/detector_service.dart` with actual TFLite calls
5. In `lib/store/detection_provider.dart`, call `DetectorService().runInference(...)` instead of `ApiService().runInference(...)`
