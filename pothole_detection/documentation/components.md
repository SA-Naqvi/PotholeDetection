# Component Library Reference

All components live in `lib/components/`. Import them directly — no barrel file needed.

---

## AppButton

`lib/components/buttons/app_button.dart`

```dart
AppButton(
  label: 'DETECT POTHOLES',
  onPressed: () {},
  variant: ButtonVariant.primary,   // primary | secondary | ghost | danger
  size: ButtonSize.large,           // small | default_ | large
  leadingIcon: Icon(Icons.play_arrow),
  isLoading: false,
  isDisabled: false,
  fullWidth: true,
)
```

Heights: `small=32dp`, `default=40dp`, `large=48dp`.  
All state transitions use `AnimatedContainer` with 150 ms.

---

## AppSlider

`lib/components/inputs/custom_slider.dart`

```dart
AppSlider(
  label: 'Confidence',
  value: 0.25,
  min: 0.10,
  max: 0.95,
  divisions: 85,
  onChanged: (v) {},
)
```

Renders label (left) and current value in Roboto Mono (right) above the track.

---

## SkeletonLoader

`lib/components/shared/skeleton_loader.dart`

```dart
// Rectangle
SkeletonLoader(width: double.infinity, height: 48)

// Circle
SkeletonLoader.circle(size: 40)
```

Gradient shimmer loops every 1500 ms. Use `SkeletonBlock` for multi-row layouts.

---

## SeverityBadge / StatusBadge

`lib/components/shared/severity_badge.dart`

```dart
SeverityBadge(severity: SeverityLevel.high)   // LOW / MEDIUM / HIGH
SeverityBadge(severity: SeverityLevel.medium, compact: true)  // smaller

StatusBadge(status: AnomalyStatus.fixed)  // Pending / Inspected / Fixed / False Positive
```

---

## MaskCanvas

`lib/components/shared/mask_canvas.dart`

```dart
MaskCanvas(
  imagePath: '/path/to/image.jpg',
  detections: result.detections,  // List<DetectionItem>
  imageWidth: 480,
  imageHeight: 480,
)
```

Draws colored bounding boxes + confidence label pills over the image using `CustomPainter`. Colors cycle through accent/severity palette per detection index.

---

## EmptyState

`lib/components/shared/empty_state.dart`

```dart
EmptyState(
  icon: Icons.folder_open_outlined,
  title: 'No inference history',
  subtitle: 'Completed analyses will appear here',
  actionLabel: 'Go to Detect',
  onAction: () => context.go('/camera'),
)
```

---

## AppToast

`lib/components/shared/toast.dart`

```dart
AppToast.show(context, 'Saved to history.', type: ToastType.success);
AppToast.show(context, 'Inference failed.', type: ToastType.error);
AppToast.show(context, 'File too large.', type: ToastType.warning);
```

Appears as a floating `SnackBar` with colored icon and `bgTertiary` background.

---

## UploadDropzone

`lib/components/inputs/upload_dropzone.dart`

```dart
UploadDropzone(
  acceptLabel: 'JPG, PNG, WebP — max 10MB',
  onFilePicked: (path) {},
  currentFilePath: _selectedPath,  // null = show dropzone; set = show preview
  onRemove: () {},
)
```

---

## SearchFilterBar

`lib/components/inputs/search_filter_bar.dart`

```dart
SearchFilterBar(
  searchController: _controller,
  severityFilter: 'all',        // 'all' | 'low' | 'medium' | 'high'
  hasActiveFilters: false,
  onSearchChanged: (v) {},
  onSeverityChanged: (v) {},
  onClearFilters: () {},
)
```

---

## AnomaliesDataTable

`lib/components/tables/anomalies_data_table.dart`

```dart
AnomaliesDataTable(
  rows: anomalies,
  selectedIds: selectedSet,
  allSelected: allSelected,
  onSelectAll: (v) {},
  onSelectRow: (id, v) {},
  onDelete: (id) {},
)
```

Includes animated hover highlight, left-border selection indicator, and per-row `PopupMenuButton`.

---

## KpiCard

`lib/components/cards/kpi_card.dart`

```dart
KpiCard(
  label: 'Total Potholes',
  value: '127',
  valueColor: AppColors.accentPrimary,
  icon: Icons.warning_amber,
)
```

---

## AppBarCustom

`lib/components/navigation/app_bar_custom.dart`

```dart
AppBarCustom(
  title: 'Road Anomaly Map',
  actions: [IconButton(...)],
)
```

Drop-in replacement for `AppBar` — same `preferredSize`, adds a 1px bottom divider.
