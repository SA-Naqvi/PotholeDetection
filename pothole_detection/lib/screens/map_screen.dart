import 'package:flutter/material.dart';
import '../utils/platform_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:intl/intl.dart';

import '../theme/colors.dart';
import '../theme/typography.dart';
import '../theme/spacing.dart';
import '../models/anomaly.dart';
import '../store/gps_provider.dart';
import '../store/anomalies_provider.dart';
import '../components/shared/severity_badge.dart';
import '../components/shared/toast.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  final MapController _mapController = MapController();
  Anomaly? _selectedAnomaly;

  Color _markerColor(SeverityLevel severity) {
    switch (severity) {
      case SeverityLevel.high:   return AppColors.severityHigh;
      case SeverityLevel.medium: return AppColors.severityMedium;
      case SeverityLevel.low:    return AppColors.severityLow;
    }
  }

  Future<void> _markFixed(String id) async {
    await ref.read(anomaliesProvider.notifier).markAsFixed(id);
    setState(() => _selectedAnomaly = null);
    if (mounted) {
      AppToast.show(context, 'Anomaly marked as fixed.', type: ToastType.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gps = ref.watch(gpsStreamProvider);
    final anomaliesAsync = ref.watch(allMapAnomaliesProvider);

    final userLatLng = gps.valueOrNull != null
        ? LatLng(gps.valueOrNull!.latitude, gps.valueOrNull!.longitude)
        : const LatLng(33.6690, 72.9970);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text('Road Anomaly Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Map',
            onPressed: () {
              ref.invalidate(allMapAnomaliesProvider);
              AppToast.show(context, 'Map data refreshed.', type: ToastType.info);
            },
          ),
          IconButton(
            icon: const Icon(Icons.my_location),
            tooltip: 'My location',
            onPressed: () => _mapController.move(userLatLng, 15),
          ),
        ],
      ),
      body: anomaliesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(
          child: Text('Failed to load map data', style: AppTypography.bodySmall),
        ),
        data: (anomalies) => Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: userLatLng,
                initialZoom: 13,
                onTap: (pos, latlng) => setState(() => _selectedAnomaly = null),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.cvlab.pothole_detection',
                ),
                MarkerLayer(
                  markers: [
                    // User location marker
                    Marker(
                      point: userLatLng,
                      width: 40,
                      height: 40,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.accentPrimary.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(4),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.accentPrimary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: AppColors.shadowElevated,
                          ),
                          child: const Icon(Icons.navigation, color: Colors.white, size: 14),
                        ),
                      ),
                    ),
                    // Anomaly markers
                    ...anomalies.where((a) => a.status != AnomalyStatus.fixed).map((a) {
                      final color = _markerColor(a.severity);
                      final isSelected = _selectedAnomaly?.id == a.id;
                      return Marker(
                        point: LatLng(a.latitude, a.longitude),
                        width: isSelected ? 48 : 40,
                        height: isSelected ? 48 : 40,
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedAnomaly = a),
                          child: AnimatedContainer(
                            duration: AppSpacing.transitionDefault,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: isSelected ? 0.3 : 0.15),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: color.withValues(alpha: isSelected ? 0.6 : 0.3),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            padding: const EdgeInsets.all(4),
                            child: Container(
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.3),
                                    blurRadius: isSelected ? 8 : 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 14),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ],
            ),

            // Stats overlay (top-right)
            Positioned(
              top: 16,
              right: 16,
              child: _StatsOverlay(anomalies: anomalies),
            ),

            // Popup on marker tap
            if (_selectedAnomaly != null)
              Positioned(
                bottom: 100, // Adjusted to sit beautifully above the floating bottom nav bar!
                left: 16,
                right: 16,
                child: _AnomalyPopup(
                  anomaly: _selectedAnomaly!,
                  onClose: () => setState(() => _selectedAnomaly = null),
                  onMarkFixed: () => _markFixed(_selectedAnomaly!.id),
                ),
              ),

            // Empty state overlay
            if (anomalies.isEmpty)
              Center(
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    margin: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AppColors.bgOverlay,
                      borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
                      border: Border.all(color: AppColors.borderSubtle),
                      boxShadow: AppColors.shadowCard,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: AppColors.bgTertiary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.map_outlined, size: 36, color: AppColors.textTertiary),
                        ),
                        const SizedBox(height: 16),
                        Text('No detections yet', style: AppTypography.h3),
                        const SizedBox(height: 4),
                        Text('Start detecting to populate the map',
                            style: AppTypography.caption, textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatsOverlay extends StatelessWidget {
  final List<Anomaly> anomalies;
  const _StatsOverlay({required this.anomalies});

  @override
  Widget build(BuildContext context) {
    final total = anomalies.length;
    final critical = anomalies.where((a) => a.severity == SeverityLevel.high).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppColors.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Total Potholes', style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(
            '$total',
            style: AppTypography.kpiValue.copyWith(
              fontSize: 24,
              color: AppColors.accentPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text('Critical Alert', style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(
            '$critical',
            style: AppTypography.h3.copyWith(color: AppColors.severityHigh, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _AnomalyPopup extends StatelessWidget {
  final Anomaly anomaly;
  final VoidCallback onClose;
  final VoidCallback onMarkFixed;

  const _AnomalyPopup({
    required this.anomaly,
    required this.onClose,
    required this.onMarkFixed,
  });

  @override
  Widget build(BuildContext context) {
    final timeAgo = _relativeTime(anomaly.timestamp);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppColors.shadowElevated,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: AppColors.bgTertiary,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderSubtle),
            ),
            child: anomaly.photoPath != null && fileExistsSync(anomaly.photoPath!)
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: pathImage(anomaly.photoPath!, fit: BoxFit.cover),
                  )
                : const Icon(Icons.warning_amber_rounded,
                    size: 32, color: AppColors.severityMedium),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text('Pothole', style: AppTypography.h4.copyWith(color: AppColors.textPrimary)),
                    const SizedBox(width: 8),
                    SeverityBadge(severity: anomaly.severity, compact: true),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${(anomaly.confidence * 100).toStringAsFixed(0)}% confidence',
                  style: AppTypography.tableData.copyWith(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.accentPrimary),
                ),
                Text('Detected $timeAgo', style: AppTypography.bodySmall),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: onMarkFixed,
                  icon: const Icon(Icons.check, size: 14),
                  label: const Text('Mark Fixed'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.severityLow,
                    side: const BorderSide(color: AppColors.severityLow),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: const Size(0, 30),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
                    textStyle: AppTypography.button.copyWith(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: AppColors.textTertiary),
            onPressed: onClose,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  String _relativeTime(String iso) {
    try {
      final dt = DateTime.parse(iso);
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return DateFormat('MMM d').format(dt);
    } catch (e) {
      return 'recently';
    }
  }
}
