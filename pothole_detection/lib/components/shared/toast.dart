import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/typography.dart';
import '../../theme/spacing.dart';

enum ToastType { success, error, warning, info }

class AppToast {
  static void show(
    BuildContext context,
    String message, {
    ToastType type = ToastType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final color = _colorFor(type);
    final icon = _iconFor(type);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message,
                  style: AppTypography.body.copyWith(color: AppColors.textPrimary)),
            ),
          ],
        ),
        backgroundColor: AppColors.bgTertiary,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.borderRadiusDefault),
          side: BorderSide(color: color.withValues(alpha: 0.3)),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  static Color _colorFor(ToastType t) {
    switch (t) {
      case ToastType.success: return AppColors.success;
      case ToastType.error:   return AppColors.error;
      case ToastType.warning: return AppColors.warning;
      case ToastType.info:    return AppColors.info;
    }
  }

  static IconData _iconFor(ToastType t) {
    switch (t) {
      case ToastType.success: return Icons.check_circle_outline;
      case ToastType.error:   return Icons.error_outline;
      case ToastType.warning: return Icons.warning_amber_outlined;
      case ToastType.info:    return Icons.info_outline;
    }
  }
}
