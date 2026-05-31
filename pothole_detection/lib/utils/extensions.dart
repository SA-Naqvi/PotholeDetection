import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/anomaly.dart';
import '../theme/colors.dart';

extension SeverityColorExt on SeverityLevel {
  Color get color {
    switch (this) {
      case SeverityLevel.high:   return AppColors.severityHigh;
      case SeverityLevel.medium: return AppColors.severityMedium;
      case SeverityLevel.low:    return AppColors.severityLow;
    }
  }
}

extension DateTimeExt on DateTime {
  String toRelative() {
    final diff = DateTime.now().difference(this);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('MMM d').format(this);
  }

  String toFormattedDate() => DateFormat('MMM d, yyyy').format(this);
}

extension StringExt on String {
  DateTime? tryParseDateTime() {
    try { return DateTime.parse(this); } catch (e) { return null; }
  }

  String toRelativeTime() => tryParseDateTime()?.toRelative() ?? this;

  String get capitalize =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  String truncate(int max) => length > max ? '${substring(0, max)}…' : this;
}

extension DoubleExt on double {
  String toConfidencePct() => '${(this * 100).toStringAsFixed(1)}%';
  String toAreaPct() => '${toStringAsFixed(1)}%';
}

extension BuildContextExt on BuildContext {
  bool get isMobile => MediaQuery.of(this).size.width < 600;
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
}
