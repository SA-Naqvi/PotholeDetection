import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/colors.dart';
import '../theme/typography.dart';
import '../theme/spacing.dart';
import '../store/ui_provider.dart';
import '../store/anomalies_provider.dart';
import '../components/inputs/custom_slider.dart';
import '../components/buttons/app_button.dart';
import '../components/shared/toast.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final countAsync = ref.watch(anomalyCountProvider);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        children: [
          _SectionHeader('Detection Settings'),
          const SizedBox(height: AppSpacing.componentGap),
          _Card(
            child: Column(
              children: [
                AppSlider(
                  label: 'Default Confidence',
                  value: (settings['defaultConfidence'] as double),
                  min: 0.10,
                  max: 0.95,
                  divisions: 85,
                  onChanged: (v) =>
                      ref.read(settingsProvider.notifier).setConfidence(v),
                ),
                const SizedBox(height: AppSpacing.sectionGap),
                AppSlider(
                  label: 'Default IoU Threshold',
                  value: (settings['defaultIou'] as double),
                  min: 0.20,
                  max: 0.80,
                  divisions: 60,
                  onChanged: (v) =>
                      ref.read(settingsProvider.notifier).setIou(v),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          _SectionHeader('Model Selection'),
          const SizedBox(height: AppSpacing.componentGap),
          _ModelSelector(
            selected: settings['selectedModel'] as String? ?? 'yolov8',
            onChanged: (id) => ref.read(settingsProvider.notifier).setModel(id),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          _SectionHeader('Model Information'),
          const SizedBox(height: AppSpacing.componentGap),
          _ModelInfoCard(
              modelId: settings['selectedModel'] as String? ?? 'yolov8'),
          const SizedBox(height: AppSpacing.sectionGap),
          _SectionHeader('Data Management'),
          const SizedBox(height: AppSpacing.componentGap),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                countAsync.when(
                  data: (count) => _InfoRow(
                    label: 'Total Records',
                    value: '$count',
                  ),
                  loading: () => const _InfoRow(label: 'Total Records', value: '…'),
                  error: (e, st) => const _InfoRow(label: 'Total Records', value: '—'),
                ),
                const Divider(height: 1, color: AppColors.borderSubtle),
                const SizedBox(height: AppSpacing.componentGap),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    AppButton(
                      label: 'Clear History',
                      onPressed: () => _confirmClearHistory(context, ref),
                      variant: ButtonVariant.danger,
                      leadingIcon: const Icon(Icons.delete_outline),
                    ),
                    AppButton(
                      label: 'Load Sample Data',
                      onPressed: () async {
                        await ref.read(databaseServiceProvider).insertMockAnomalies(force: true);
                        ref.invalidate(anomalyCountProvider);
                        ref.invalidate(severityCountsProvider);
                        ref.invalidate(allMapAnomaliesProvider);
                        await ref.read(anomaliesProvider.notifier).loadAnomalies();
                        if (context.mounted) {
                          AppToast.show(
                            context,
                            'Sample data loaded in the database.',
                            type: ToastType.success,
                          );
                        }
                      },
                      variant: ButtonVariant.secondary,
                      leadingIcon: const Icon(Icons.download_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Clear History deletes all detection records. Load Sample Data populates mock anomalies near G-11/1 Islamabad.',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sectionGap),
          _SectionHeader('About'),
          const SizedBox(height: AppSpacing.componentGap),
          const _Card(
            child: Column(
              children: [
                _InfoRow(label: 'App Version', value: '1.0.0'),
                Divider(height: 1, color: AppColors.borderSubtle),
                _InfoRow(label: 'Build', value: '1'),
                Divider(height: 1, color: AppColors.borderSubtle),
                _InfoRow(label: 'Platform', value: 'Android / iOS'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.majorSectionGap),
        ],
      ),
    );
  }

  Future<void> _confirmClearHistory(
      BuildContext context, WidgetRef ref) async {
    final count =
        await ref.read(databaseServiceProvider).getAnomalyCount();
    if (!context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All History'),
        content: Text(
          'Delete all $count records? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(anomaliesProvider.notifier).clearAll();
      if (context.mounted) {
        AppToast.show(
          context,
          'All history cleared.',
          type: ToastType.success,
        );
      }
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(title, style: AppTypography.h3);
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(AppSpacing.cardBorderRadius),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: child,
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodySmall),
          Text(
            value,
            style: AppTypography.tableData.copyWith(
              color: AppColors.textPrimary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Model data ───────────────────────────────────────────────────────────────

const _kModels = [
  {
    'id': 'yolov8',
    'name': 'YOLOv8n',
    'label': 'YOLOv8',
    'description': 'Faster inference, lower memory',
    'inferenceTime': '~30 ms',
    'inputSize': '640×640',
    'framework': 'Ultralytics',
    'version': '8.x',
  },
  {
    'id': 'yolo11',
    'name': 'YOLO11n',
    'label': 'YOLO11',
    'description': 'Newer architecture, higher accuracy',
    'inferenceTime': '~45 ms',
    'inputSize': '640×640',
    'framework': 'Ultralytics',
    'version': '11.x',
  },
];

Map<String, String> _modelData(String modelId) =>
    _kModels.firstWhere((m) => m['id'] == modelId,
        orElse: () => _kModels.first);

// ── Model Selector ────────────────────────────────────────────────────────────

class _ModelSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const _ModelSelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: _kModels.map((m) {
        final id = m['id']!;
        final isActive = id == selected;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: id == _kModels.last['id'] ? 0 : 10,
            ),
            child: GestureDetector(
              onTap: () => onChanged(id),
              child: AnimatedContainer(
                duration: AppSpacing.transitionDefault,
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 18),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.accentSubtle
                      : AppColors.bgSecondary,
                  borderRadius: BorderRadius.circular(
                      AppSpacing.borderRadiusDefault),
                  border: Border.all(
                    color: isActive
                        ? AppColors.accentPrimary
                        : AppColors.borderDefault,
                    width: isActive ? 2 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AnimatedContainer(
                          duration: AppSpacing.transitionDefault,
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isActive
                                  ? AppColors.accentPrimary
                                  : AppColors.textTertiary,
                              width: 2,
                            ),
                            color: isActive
                                ? AppColors.accentPrimary
                                : Colors.transparent,
                          ),
                          child: isActive
                              ? const Icon(Icons.check,
                                  size: 10,
                                  color: AppColors.textInverse)
                              : null,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          m['label']!,
                          style: AppTypography.body.copyWith(
                            fontWeight: FontWeight.w700,
                            color: isActive
                                ? AppColors.accentPrimary
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      m['description']!,
                      style: AppTypography.caption,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      m['inferenceTime']!,
                      style: AppTypography.caption.copyWith(
                        fontFamily: 'Roboto Mono',
                        color: isActive
                            ? AppColors.accentPrimary
                            : AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ── Model Info Card ───────────────────────────────────────────────────────────

class _ModelInfoCard extends StatelessWidget {
  final String modelId;
  const _ModelInfoCard({required this.modelId});

  @override
  Widget build(BuildContext context) {
    final m = _modelData(modelId);
    return _Card(
      child: Column(
        children: [
          _InfoRow(label: 'Model', value: '${m['name']} Detection'),
          const Divider(height: 1, color: AppColors.borderSubtle),
          _InfoRow(label: 'Version', value: m['version']!),
          const Divider(height: 1, color: AppColors.borderSubtle),
          _InfoRow(label: 'Input Size', value: m['inputSize']!),
          const Divider(height: 1, color: AppColors.borderSubtle),
          _InfoRow(label: 'Framework', value: m['framework']!),
          const Divider(height: 1, color: AppColors.borderSubtle),
          _InfoRow(label: 'Avg Inference Time', value: m['inferenceTime']!),
        ],
      ),
    );
  }
}
