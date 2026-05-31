import 'package:flutter/material.dart';
import '../../models/anomaly.dart';
import '../../theme/colors.dart';
import '../../theme/typography.dart';

class SeverityBadge extends StatelessWidget {
  final SeverityLevel severity;
  final bool compact;

  const SeverityBadge({
    super.key,
    required this.severity,
    this.compact = false,
  });

  Color get _bgColor {
    switch (severity) {
      case SeverityLevel.high:
        return AppColors.severityHigh.withValues(alpha:0.15);
      case SeverityLevel.medium:
        return AppColors.severityMedium.withValues(alpha:0.15);
      case SeverityLevel.low:
        return AppColors.severityLow.withValues(alpha:0.15);
    }
  }

  Color get _textColor {
    switch (severity) {
      case SeverityLevel.high:
        return AppColors.severityHigh;
      case SeverityLevel.medium:
        return AppColors.severityMedium;
      case SeverityLevel.low:
        return AppColors.severityLow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: _textColor.withValues(alpha: 0.2)),
      ),
      child: Text(
        severity.label,
        style: AppTypography.caption.copyWith(
          color: _textColor,
          fontSize: compact ? 9 : 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  final AnomalyStatus status;

  const StatusBadge({super.key, required this.status});

  Color get _color {
    switch (status) {
      case AnomalyStatus.pending:
        return AppColors.textTertiary;
      case AnomalyStatus.inspected:
        return AppColors.accentPrimary;
      case AnomalyStatus.fixed:
        return AppColors.severityLow;
      case AnomalyStatus.falsePositive:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: _color.withValues(alpha: 0.2)),
      ),
      child: Text(
        status.label,
        style: AppTypography.caption.copyWith(
          color: _color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
