import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/typography.dart';
import '../../theme/spacing.dart';

enum ButtonVariant { primary, secondary, ghost, danger }

enum ButtonSize { small, default_, large }

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final ButtonSize size;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final bool isLoading;
  final bool isDisabled;
  final bool fullWidth;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.default_,
    this.leadingIcon,
    this.trailingIcon,
    this.isLoading = false,
    this.isDisabled = false,
    this.fullWidth = false,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isHovered = false;
  bool _isPressed = false;
  double _scale = 1.0;

  double get _height {
    switch (widget.size) {
      case ButtonSize.small:
        return AppSpacing.buttonHeightSmall;
      case ButtonSize.large:
        return AppSpacing.buttonHeightLarge;
      default:
        return AppSpacing.buttonHeight;
    }
  }

  double get _hPadding {
    switch (widget.size) {
      case ButtonSize.small:
        return AppSpacing.buttonPaddingHorizontalSmall;
      case ButtonSize.large:
        return AppSpacing.buttonPaddingHorizontalLarge;
      default:
        return AppSpacing.buttonPaddingHorizontal;
    }
  }

  Color get _bgColor {
    if (widget.isDisabled || widget.isLoading) {
      switch (widget.variant) {
        case ButtonVariant.primary:
          return AppColors.accentPrimary.withValues(alpha: 0.4);
        case ButtonVariant.danger:
          return AppColors.error.withValues(alpha: 0.4);
        default:
          return Colors.transparent;
      }
    }
    switch (widget.variant) {
      case ButtonVariant.primary:
        return _isHovered || _isPressed
            ? AppColors.accentHover
            : AppColors.accentPrimary;
      case ButtonVariant.secondary:
        return _isHovered
            ? AppColors.bgTertiary
            : AppColors.bgSecondary;
      case ButtonVariant.ghost:
        return _isHovered
            ? AppColors.bgTertiary
            : Colors.transparent;
      case ButtonVariant.danger:
        return _isHovered || _isPressed
            ? AppColors.error
            : AppColors.error.withValues(alpha: 0.08);
    }
  }

  Color get _textColor {
    if (widget.isDisabled || widget.isLoading) {
      switch (widget.variant) {
        case ButtonVariant.primary:
          return AppColors.textInverse.withValues(alpha: 0.6);
        default:
          return AppColors.textTertiary;
      }
    }
    switch (widget.variant) {
      case ButtonVariant.primary:
        return AppColors.textInverse;
      case ButtonVariant.danger:
        return _isHovered || _isPressed ? AppColors.textInverse : AppColors.error;
      default:
        return _isHovered ? AppColors.textPrimary : AppColors.textSecondary;
    }
  }

  Border? get _border {
    if (widget.variant == ButtonVariant.secondary) {
      return Border.all(color: AppColors.borderDefault);
    }
    if (widget.variant == ButtonVariant.danger && !_isHovered && !_isPressed) {
      return Border.all(color: AppColors.error.withValues(alpha: 0.3));
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final bool effectivelyDisabled =
        widget.isDisabled || widget.isLoading;

    return MouseRegion(
      onEnter: (_) {
        if (!effectivelyDisabled) setState(() => _isHovered = true);
      },
      onExit: (_) => setState(() => _isHovered = false),
      cursor: effectivelyDisabled
          ? SystemMouseCursors.forbidden
          : SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) {
          if (!effectivelyDisabled) {
            setState(() {
              _isPressed = true;
              _scale = 0.96;
            });
          }
        },
        onTapUp: (_) => setState(() {
          _isPressed = false;
          _scale = 1.0;
        }),
        onTapCancel: () => setState(() {
          _isPressed = false;
          _scale = 1.0;
        }),
        onTap: effectivelyDisabled ? null : widget.onPressed,
        child: AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 100),
          child: AnimatedContainer(
            duration: AppSpacing.transitionDefault,
            height: _height,
            width: widget.fullWidth ? double.infinity : null,
            padding: EdgeInsets.symmetric(horizontal: _hPadding),
            decoration: BoxDecoration(
              color: widget.variant == ButtonVariant.primary && !effectivelyDisabled
                  ? null
                  : _bgColor,
              gradient: widget.variant == ButtonVariant.primary && !effectivelyDisabled
                  ? const LinearGradient(
                      colors: [AppColors.accentPrimary, Color(0xFF6366F1)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              borderRadius:
                  BorderRadius.circular(AppSpacing.borderRadiusDefault),
              border: _border,
              boxShadow: widget.variant == ButtonVariant.primary && !effectivelyDisabled
                  ? [
                      BoxShadow(
                        color: AppColors.accentPrimary.withValues(alpha: _isHovered ? 0.25 : 0.15),
                        blurRadius: _isHovered ? 12 : 8,
                        offset: Offset(0, _isHovered ? 4 : 2),
                      )
                    ]
                  : (_isHovered && widget.variant == ButtonVariant.secondary
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          )
                        ]
                      : null),
            ),
            child: Row(
              mainAxisSize:
                  widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isLoading) ...[
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: _textColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                ] else if (widget.leadingIcon != null) ...[
                  IconTheme(
                    data: IconThemeData(color: _textColor, size: 16),
                    child: widget.leadingIcon!,
                  ),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    style: AppTypography.button.copyWith(color: _textColor),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                if (widget.trailingIcon != null && !widget.isLoading) ...[
                  const SizedBox(width: 8),
                  IconTheme(
                    data: IconThemeData(color: _textColor, size: 16),
                    child: widget.trailingIcon!,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
