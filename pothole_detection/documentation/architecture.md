# Architecture Overview

## Folder Structure

```
lib/
├── main.dart                    Entry point — ProviderScope + MaterialApp.router
├── theme/
│   ├── colors.dart              All Color constants (AppColors)
│   ├── typography.dart          All TextStyle definitions (AppTypography)
│   ├── spacing.dart             Sizing constants, animation durations (AppSpacing)
│   └── app_theme.dart           Material 3 ThemeData wired to AppColors/AppTypography
│
├── models/
│   ├── anomaly.dart             Anomaly entity + SeverityLevel + AnomalyStatus enums
│   ├── location_data.dart       GPS location snapshot (lat/lng/speed/heading)
│   └── detection_state.dart     DetectionState, DetectionResult, DetectionItem
│
├── services/                    Pure Dart singletons — no Flutter dependencies
│   ├── database_service.dart    SQLite CRUD (sqflite); all queries in one place
│   ├── gps_service.dart         Wraps geolocator into a broadcast Stream
│   ├── api_service.dart         HTTP multipart to /api/infer; mock fallback
│   ├── camera_service.dart      Wraps camera package (CameraController lifecycle)
│   └── detector_service.dart    Stub for on-device TFLite/ONNX inference
│
├── store/                       Riverpod providers
│   ├── gps_provider.dart        StreamProvider<LocationData> from GpsService
│   ├── camera_provider.dart     StateNotifierProvider<CameraState> — start/stop/capture
│   ├── detection_provider.dart  StateNotifierProvider<DetectionState> — run inference
│   ├── anomalies_provider.dart  StateNotifierProvider<AsyncValue<List<Anomaly>>>
│   └── ui_provider.dart         InputTab, confidence, iou, mapType, history filters
│
├── screens/
│   ├── camera_screen.dart       Detect tab: image/video/stream input + results
│   ├── map_screen.dart          Map tab: flutter_map + GPS marker + anomaly pins
│   ├── history_screen.dart      History tab: paginated table + search/filter/delete
│   └── settings_screen.dart     Settings: sliders, model info, clear history
│
├── components/
│   ├── buttons/app_button.dart  4 variants × 3 sizes, hover/active/loading/disabled
│   ├── inputs/
│   │   ├── custom_slider.dart       Label + value + themed SliderTheme
│   │   ├── upload_dropzone.dart     Tap-to-pick with image preview + remove
│   │   └── search_filter_bar.dart   Search TextField + severity DropdownButton
│   ├── cards/kpi_card.dart          Stat card (label + kpiValue typography)
│   ├── shared/
│   │   ├── skeleton_loader.dart     Shimmer animation via AnimationController
│   │   ├── severity_badge.dart      SeverityBadge + StatusBadge colored pills
│   │   ├── empty_state.dart         Icon + heading + subtitle + optional CTA
│   │   ├── mask_canvas.dart         CustomPainter drawing bboxes + confidence pills
│   │   └── toast.dart               ScaffoldMessenger.showSnackBar wrapper
│   ├── navigation/
│   │   ├── app_scaffold.dart        StatefulShellRoute body + bottom nav
│   │   ├── bottom_nav_bar.dart      3-tab animated icon nav bar
│   │   └── app_bar_custom.dart      AppBar with bottom divider
│   └── tables/
│       └── anomalies_data_table.dart  Checkbox, hover, severity, status, menu
│
└── utils/
    ├── app_router.dart    GoRouter config (StatefulShellRoute + /settings)
    ├── constants.dart     AppConstants — URLs, defaults, pref keys
    ├── extensions.dart    Extensions on SeverityLevel, DateTime, String, double, BuildContext
    └── validators.dart    File type, size, confidence, coordinate validators
```

---

## Data Flow

```
User taps "DETECT POTHOLES"
        │
        ▼
DetectionNotifier.runDetection()
        │
        ├─► ApiService.runInference()  ──► POST /api/infer
        │           │                           │
        │           │ (offline/error)            │ 200 OK
        │           ▼                           ▼
        │    mock DetectionResult      parse JSON → DetectionResult
        │
        ▼
DetectionState(status: success, result: DetectionResult)
        │
        ▼
_ResultsView renders MaskCanvas + DetectionTable
        │
User taps "Save to History"
        │
        ▼
anomaliesProvider.notifier.addAnomaly(Anomaly)
        │
        ▼
DatabaseService.insertAnomaly()  ──► SQLite
        │
        ▼
Map screen reads allMapAnomaliesProvider (FutureProvider)
History screen queries DatabaseService directly with pagination
```

---

## State Providers at a Glance

| Provider | Type | Scope |
|---|---|---|
| `gpsStreamProvider` | `StreamProvider<LocationData>` | App lifetime |
| `cameraProvider` | `StateNotifierProvider<CameraState>` | App lifetime |
| `detectionProvider` | `StateNotifierProvider<DetectionState>` | App lifetime |
| `anomaliesProvider` | `StateNotifierProvider<AsyncValue<List<Anomaly>>>` | App lifetime |
| `allMapAnomaliesProvider` | `FutureProvider<List<Anomaly>>` | Map screen |
| `anomalyCountProvider` | `FutureProvider<int>` | Settings screen |
| `inputTabProvider` | `StateProvider<InputTab>` | Camera screen |
| `confidenceProvider` | `StateProvider<double>` | Camera/Settings |
| `iouThresholdProvider` | `StateProvider<double>` | Camera/Settings |
| `settingsProvider` | `StateNotifierProvider<Map>` | Settings screen |

---

## Database Schema

```sql
CREATE TABLE anomalies (
    id              TEXT PRIMARY KEY,
    detection_type  TEXT NOT NULL,       -- 'pothole'
    confidence      REAL NOT NULL,       -- 0.0–1.0
    latitude        REAL NOT NULL,
    longitude       REAL NOT NULL,
    heading         REAL,                -- degrees
    speed           REAL,                -- m/s
    timestamp       TEXT NOT NULL,       -- ISO 8601
    worker_id       TEXT,
    status          TEXT DEFAULT 'pending',   -- pending|inspected|fixed|false_positive
    photo_path      TEXT,
    created_at      TEXT DEFAULT CURRENT_TIMESTAMP,
    severity        TEXT DEFAULT 'low',       -- low|medium|high
    area            REAL,                -- % of frame
    filename        TEXT
);
```

Three indexes: `(latitude, longitude)`, `(timestamp)`, `(status)`.

---

## Navigation Graph

```
ProviderScope
└── MaterialApp.router (GoRouter)
    └── StatefulShellRoute  ← preserves tab scroll position
        ├── /camera   → CameraScreen
        ├── /map      → MapScreen
        └── /history  → HistoryScreen
    /settings  → SettingsScreen  (pushed on top, outside shell)
```
