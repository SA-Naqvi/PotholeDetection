import '../utils/platform_image.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../theme/colors.dart';
import '../theme/typography.dart';
import '../theme/spacing.dart';
import '../models/anomaly.dart';
import '../models/detection_state.dart';
import '../models/location_data.dart';
import '../store/camera_provider.dart';
import '../store/detection_provider.dart';
import '../store/gps_provider.dart';
import '../store/ui_provider.dart';
import '../store/anomalies_provider.dart';
import '../components/buttons/app_button.dart';
import '../components/inputs/custom_slider.dart';
import '../components/shared/mask_canvas.dart';
import '../components/shared/skeleton_loader.dart';
import '../components/shared/severity_badge.dart';
import '../components/shared/toast.dart';

class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> {
  final _picker = ImagePicker();
  String? _selectedImagePath;

  Future<void> _pickImage() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      setState(() => _selectedImagePath = file.path);
      ref.read(detectionProvider.notifier).setImagePath(file.path);
    }
  }

  Future<void> _runDetection() async {
    if (_selectedImagePath == null) {
      AppToast.show(context, 'Please select an image first.', type: ToastType.warning);
      return;
    }
    final confidence = ref.read(confidenceProvider);
    final iou = ref.read(iouThresholdProvider);
    final modelId = ref.read(settingsProvider)['selectedModel'] as String? ?? 'yolov8';
    await ref.read(detectionProvider.notifier).runDetection(
      imagePath: _selectedImagePath!,
      confidence: confidence,
      iouThreshold: iou,
      modelId: modelId,
    );
    final state = ref.read(detectionProvider);
    if (state.hasError && mounted) {
      AppToast.show(context, 'Inference failed. Please try again.', type: ToastType.error);
    }
  }

  void _resetInference() {
    ref.read(detectionProvider.notifier).reset();
    setState(() {
      _selectedImagePath = null;
    });
    AppToast.show(context, 'Detection state reset.', type: ToastType.info);
  }

  Future<void> _saveToHistory() async {
    final result = ref.read(detectionProvider).result;
    if (result == null) return;
    final location = ref.read(currentLocationProvider);
    final id = const Uuid().v4();
    final now = DateTime.now().toIso8601String();

    for (final detection in result.detections) {
      final anomaly = Anomaly(
        id: '${id}_${detection.index}',
        detectionType: 'pothole',
        confidence: detection.confidence,
        latitude: location?.latitude ?? 33.6844,
        longitude: location?.longitude ?? 73.0479,
        heading: location?.heading,
        speed: location?.speed,
        timestamp: now,
        createdAt: now,
        severity: detection.severity,
        area: detection.area,
        photoPath: _selectedImagePath,
        filename: _selectedImagePath != null ? pathBasename(_selectedImagePath!) : null,
      );
      await ref.read(anomaliesProvider.notifier).addAnomaly(anomaly);
    }

    if (mounted) {
      AppToast.show(context, '${result.count} detection(s) saved to history.', type: ToastType.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tab = ref.watch(inputTabProvider);
    final confidence = ref.watch(confidenceProvider);
    final iou = ref.watch(iouThresholdProvider);
    final detection = ref.watch(detectionProvider);
    final gps = ref.watch(gpsStreamProvider);
    final camState = ref.watch(cameraProvider);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text('Pothole Detection'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _resetInference,
            tooltip: 'Reset Detection',
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 720;
          if (isWide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 320,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 80),
                    child: _InputPanel(
                      tab: tab,
                      confidence: confidence,
                      iou: iou,
                      selectedImagePath: _selectedImagePath,
                      onTabChanged: (t) => ref.read(inputTabProvider.notifier).state = t,
                      onPickImage: _pickImage,
                      onConfidenceChanged: (v) => ref.read(confidenceProvider.notifier).state = v,
                      onIouChanged: (v) => ref.read(iouThresholdProvider.notifier).state = v,
                      onDetect: _runDetection,
                      isLoading: detection.isLoading,
                    ),
                  ),
                ),
                const VerticalDivider(width: 1, color: AppColors.borderSubtle),
                Expanded(
                  child: _ResultsPanel(
                    detection: detection,
                    gps: gps,
                    cameraState: camState,
                    onSave: _saveToHistory,
                    onRetry: _runDetection,
                    onReset: _resetInference,
                  ),
                ),
              ],
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 100),
            child: Column(
              children: [
                _InputPanel(
                  tab: tab,
                  confidence: confidence,
                  iou: iou,
                  selectedImagePath: _selectedImagePath,
                  onTabChanged: (t) => ref.read(inputTabProvider.notifier).state = t,
                  onPickImage: _pickImage,
                  onConfidenceChanged: (v) => ref.read(confidenceProvider.notifier).state = v,
                  onIouChanged: (v) => ref.read(iouThresholdProvider.notifier).state = v,
                  onDetect: _runDetection,
                  isLoading: detection.isLoading,
                  compact: true,
                ),
                _ResultsPanel(
                  detection: detection,
                  gps: gps,
                  cameraState: camState,
                  onSave: _saveToHistory,
                  onRetry: _runDetection,
                  onReset: _resetInference,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ── Input Panel ────────────────────────────────────────────────────────────

class _InputPanel extends StatelessWidget {
  final InputTab tab;
  final double confidence;
  final double iou;
  final String? selectedImagePath;
  final ValueChanged<InputTab> onTabChanged;
  final VoidCallback onPickImage;
  final ValueChanged<double> onConfidenceChanged;
  final ValueChanged<double> onIouChanged;
  final VoidCallback onDetect;
  final bool isLoading;
  final bool compact;

  const _InputPanel({
    required this.tab,
    required this.confidence,
    required this.iou,
    required this.selectedImagePath,
    required this.onTabChanged,
    required this.onPickImage,
    required this.onConfidenceChanged,
    required this.onIouChanged,
    required this.onDetect,
    required this.isLoading,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppColors.shadowCard,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'INFERENCE SETUP',
            style: AppTypography.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _TabSwitcher(current: tab, onChanged: onTabChanged),
          const SizedBox(height: 20),
          if (tab == InputTab.image) _ImageTabContent(
            selectedPath: selectedImagePath,
            onPickImage: onPickImage,
          ),
          if (tab == InputTab.video) _VideoTabContent(onPickFile: onPickImage),
          if (tab == InputTab.stream) const _StreamTabContent(),
          const SizedBox(height: 20),
          AppSlider(
            label: 'Confidence Threshold',
            value: confidence,
            min: 0.10,
            max: 0.95,
            divisions: 85,
            onChanged: onConfidenceChanged,
          ),
          const SizedBox(height: 16),
          AppSlider(
            label: 'IoU Threshold',
            value: iou,
            min: 0.20,
            max: 0.80,
            divisions: 60,
            onChanged: onIouChanged,
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'DETECT POTHOLES',
            onPressed: onDetect,
            variant: ButtonVariant.primary,
            size: ButtonSize.large,
            leadingIcon: const Icon(Icons.play_arrow_rounded),
            isLoading: isLoading,
            fullWidth: true,
          ),
        ],
      ),
    );
  }
}

class _TabSwitcher extends StatelessWidget {
  final InputTab current;
  final ValueChanged<InputTab> onChanged;

  const _TabSwitcher({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: InputTab.values.map((t) {
          final active = t == current;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(t),
              child: AnimatedContainer(
                duration: AppSpacing.transitionDefault,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: active ? AppColors.bgSecondary : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  t.name[0].toUpperCase() + t.name.substring(1),
                  style: AppTypography.button.copyWith(
                    color: active ? AppColors.accentPrimary : AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _ImageTabContent extends StatelessWidget {
  final String? selectedPath;
  final VoidCallback onPickImage;

  const _ImageTabContent({this.selectedPath, required this.onPickImage});

  @override
  Widget build(BuildContext context) {
    if (selectedPath != null) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
          border: Border.all(color: AppColors.borderSubtle),
          boxShadow: AppColors.shadowCard,
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.borderRadiusDefault),
              child: pathImage(selectedPath!, height: 150, width: double.infinity),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  const Icon(Icons.image_outlined, size: 16, color: AppColors.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      pathBasename(selectedPath!),
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                    onPressed: onPickImage,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: onPickImage,
      child: Container(
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
          border: Border.all(
            color: AppColors.borderDefault,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: AppColors.accentSubtle,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.cloud_upload_outlined, size: 28, color: AppColors.accentPrimary),
            ),
            const SizedBox(height: 10),
            Text(
              'Select an image',
              style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              'JPG, PNG, WebP',
              style: AppTypography.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoTabContent extends StatelessWidget {
  final VoidCallback onPickFile;
  const _VideoTabContent({required this.onPickFile});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPickFile,
      child: Container(
        height: 150,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
          border: Border.all(color: AppColors.borderDefault, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: AppColors.accentSubtle,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.video_file_outlined, size: 28, color: AppColors.accentPrimary),
            ),
            const SizedBox(height: 10),
            Text(
              'Select a video',
              style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              'MP4, AVI, MOV',
              style: AppTypography.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _StreamTabContent extends ConsumerWidget {
  const _StreamTabContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cam = ref.watch(cameraProvider);
    final notifier = ref.read(cameraProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(AppSpacing.borderRadiusDefault),
            border: Border.all(color: AppColors.borderDefault),
            boxShadow: AppColors.shadowCard,
          ),
          child: Row(
            children: [
              const Icon(Icons.videocam_outlined, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  cam.cameras.isNotEmpty
                      ? cam.cameras.first.name
                      : 'Device Camera',
                  style: AppTypography.body.copyWith(fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.expand_more, size: 16, color: AppColors.textTertiary),
            ],
          ),
        ),
        if (cam.errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(cam.errorMessage!, style: AppTypography.caption.copyWith(color: AppColors.error)),
        ],
        const SizedBox(height: 12),
        AppButton(
          label: cam.isStreaming ? 'STOP STREAM' : 'START STREAM',
          onPressed: cam.isInitializing
              ? null
              : () async {
                  if (cam.isStreaming) {
                    await notifier.stopStream();
                  } else {
                    await notifier.startStream();
                  }
                },
          variant: cam.isStreaming ? ButtonVariant.danger : ButtonVariant.primary,
          size: ButtonSize.default_,
          leadingIcon: Icon(cam.isStreaming ? Icons.stop_rounded : Icons.videocam_rounded),
          isLoading: cam.isInitializing,
          fullWidth: true,
        ),
      ],
    );
  }
}

// ── Results Panel ──────────────────────────────────────────────────────────

class _ResultsPanel extends StatelessWidget {
  final DetectionState detection;
  final AsyncValue<LocationData> gps;
  final CameraState? cameraState;
  final VoidCallback onSave;
  final VoidCallback onRetry;
  final VoidCallback onReset;

  const _ResultsPanel({
    required this.detection,
    required this.gps,
    this.cameraState,
    required this.onSave,
    required this.onRetry,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GpsOverlay(gps: gps),
          const SizedBox(height: AppSpacing.componentGap),
          _buildMainContent(context),
        ],
      ),
    );
  }

  Widget _buildMainContent(BuildContext context) {
    final ctrl = cameraState?.controller;
    if (cameraState != null && cameraState!.isStreaming && ctrl != null) {
      return _CameraPreviewWidget(controller: ctrl);
    }
    if (cameraState != null && cameraState!.isInitializing) {
      return _LoadingView();
    }
    if (detection.isLoading) return _LoadingView();
    if (detection.hasResult) return _ResultsView(detection: detection, onSave: onSave, onReset: onReset);
    if (detection.hasError) return _ErrorView(onRetry: onRetry);
    if (detection.currentImagePath != null) {
      return _SelectedImagePreview(
        imagePath: detection.currentImagePath!,
        onDetect: onRetry,
        onReset: onReset,
      );
    }
    return _EmptyResultView();
  }
}

class _CameraPreviewWidget extends StatelessWidget {
  final CameraController controller;
  const _CameraPreviewWidget({required this.controller});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
      child: AspectRatio(
        aspectRatio: controller.value.aspectRatio,
        child: CameraPreview(controller),
      ),
    );
  }
}

class _SelectedImagePreview extends StatelessWidget {
  final String imagePath;
  final VoidCallback onDetect;
  final VoidCallback onReset;

  const _SelectedImagePreview({
    required this.imagePath,
    required this.onDetect,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppColors.shadowCard,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SELECTED IMAGE',
                style: AppTypography.caption.copyWith(fontWeight: FontWeight.w700, color: AppColors.textSecondary),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded, size: 20, color: AppColors.textTertiary),
                onPressed: onReset,
                tooltip: 'Remove',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderSubtle),
              boxShadow: AppColors.shadowElevated,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: pathImage(imagePath, width: double.infinity, height: 280),
            ),
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'RUN DETECTION INFERENCE',
            onPressed: onDetect,
            variant: ButtonVariant.primary,
            size: ButtonSize.large,
            leadingIcon: const Icon(Icons.rocket_launch_rounded),
            fullWidth: true,
          ),
        ],
      ),
    );
  }
}

class _GpsOverlay extends StatelessWidget {
  final AsyncValue<LocationData> gps;
  const _GpsOverlay({required this.gps});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppColors.shadowCard,
      ),
      child: gps.when(
        data: (loc) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _GpsStat(icon: Icons.location_on_outlined, value: loc.formattedCoords),
            _GpsStat(icon: Icons.speed_outlined, value: loc.formattedSpeed),
            _GpsStat(icon: Icons.navigation_outlined, value: loc.formattedHeading),
          ],
        ),
        loading: () => Row(children: [
          const Icon(Icons.sensors_rounded, size: 16, color: AppColors.accentPrimary),
          const SizedBox(width: 8),
          Text('Acquiring GPS Signal...', style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600)),
        ]),
        error: (err, st) => Row(children: [
          const Icon(Icons.location_off_outlined, size: 16, color: AppColors.textTertiary),
          const SizedBox(width: 8),
          Text('GPS Offline', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ]),
      ),
    );
  }
}

class _GpsStat extends StatelessWidget {
  final IconData icon;
  final String value;
  const _GpsStat({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.accentPrimary),
        const SizedBox(width: 6),
        Text(value, style: AppTypography.caption.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _EmptyResultView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppColors.shadowCard,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.bgTertiary,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.document_scanner_outlined, size: 40, color: AppColors.textTertiary),
          ),
          const SizedBox(height: 16),
          Text(
            'Select an image & start analysis',
            style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text('Results and metrics will display here', style: AppTypography.caption),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonLoader(width: double.infinity, height: 280, borderRadius: 16),
        const SizedBox(height: 16),
        SkeletonLoader(width: double.infinity, height: 52, borderRadius: 12),
        const SizedBox(height: 16),
        SkeletonLoader(width: double.infinity, height: 120, borderRadius: 16),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppColors.shadowCard,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.error_outline_rounded, size: 36, color: AppColors.error),
          ),
          const SizedBox(height: 16),
          Text('Inference failed', style: AppTypography.h3.copyWith(color: AppColors.error)),
          const SizedBox(height: 4),
          Text('Please check the input & try again', style: AppTypography.bodySmall),
          const SizedBox(height: 20),
          AppButton(label: 'Retry Detection', onPressed: onRetry, variant: ButtonVariant.secondary),
        ],
      ),
    );
  }
}

class _ResultsView extends StatelessWidget {
  final DetectionState detection;
  final VoidCallback onSave;
  final VoidCallback onReset;

  const _ResultsView({
    required this.detection,
    required this.onSave,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final result = detection.result!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (detection.currentImagePath != null)
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
              boxShadow: AppColors.shadowElevated,
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
              child: SizedBox(
                width: double.infinity,
                height: 260,
                child: result.detections.isNotEmpty
                    ? MaskCanvas(
                        imagePath: detection.currentImagePath!,
                        detections: result.detections,
                        imageWidth: 480,
                        imageHeight: 480,
                      )
                    : pathImage(detection.currentImagePath!, width: double.infinity, height: 260),
              ),
            ),
          ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(AppSpacing.borderRadiusDefault),
            border: Border.all(color: AppColors.borderSubtle),
            boxShadow: AppColors.shadowCard,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${result.count} pothole${result.count == 1 ? '' : 's'} detected',
                style: AppTypography.body.copyWith(fontWeight: FontWeight.w700),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.bgTertiary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text('${result.inferenceTimeMs}ms',
                        style: AppTypography.tableData.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accentSubtle,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text('Avg: ${(result.avgConfidence * 100).toStringAsFixed(1)}%',
                        style: AppTypography.tableData.copyWith(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.accentPrimary)),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _DetectionTable(detections: result.detections),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppButton(
              label: 'Reset / Start New',
              onPressed: onReset,
              variant: ButtonVariant.secondary,
              leadingIcon: const Icon(Icons.refresh_rounded),
            ),
            AppButton(
              label: 'Save to History',
              onPressed: onSave,
              variant: ButtonVariant.primary,
              leadingIcon: const Icon(Icons.save_outlined),
            ),
          ],
        ),
      ],
    );
  }
}

class _DetectionTable extends StatelessWidget {
  final List<DetectionItem> detections;
  const _DetectionTable({required this.detections});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppColors.shadowCard,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
        child: Column(
          children: [
            _TableHeader(),
            ...detections.map((d) => _TableRow(item: d)),
          ],
        ),
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: AppColors.bgTertiary,
      child: Row(
        children: [
          _HeaderCell('#', flex: 1),
          _HeaderCell('Confidence', flex: 3),
          _HeaderCell('Area %', flex: 2),
          _HeaderCell('Severity', flex: 3),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final int flex;
  const _HeaderCell(this.text, {required this.flex});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text.toUpperCase(),
        style: AppTypography.caption.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _TableRow extends StatefulWidget {
  final DetectionItem item;
  const _TableRow({required this.item});

  @override
  State<_TableRow> createState() => _TableRowState();
}

class _TableRowState extends State<_TableRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: AppSpacing.transitionDefault,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _hovered ? AppColors.bgTertiary.withValues(alpha: 0.5) : Colors.transparent,
          border: const Border(bottom: BorderSide(color: AppColors.borderSubtle)),
        ),
        child: Row(
          children: [
            Expanded(flex: 1, child: Text('${widget.item.index}', style: AppTypography.tableData.copyWith(color: AppColors.textSecondary))),
            Expanded(
              flex: 3,
              child: Text(
                '${(widget.item.confidence * 100).toStringAsFixed(1)}%',
                style: AppTypography.tableData.copyWith(fontWeight: FontWeight.w600, color: AppColors.accentPrimary),
              ),
            ),
            Expanded(
              flex: 2,
              child: Text(
                '${widget.item.area.toStringAsFixed(1)}%',
                style: AppTypography.tableData.copyWith(color: AppColors.textPrimary),
              ),
            ),
            Expanded(
              flex: 3,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SeverityBadge(severity: widget.item.severity, compact: true),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
