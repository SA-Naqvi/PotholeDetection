# Flutter Pothole Detection App — Comprehensive UI Specification

## Design System & Implementation Guide

---

## 1. COLOR PALETTE & DESIGN TOKENS

### Core Colors
```dart
// lib/theme/colors.dart

class AppColors {
  // Primary backgrounds
  static const Color bgPrimary = Color(0xFF1a1a3e);      // Deep navy
  static const Color bgSecondary = Color(0xFF232352);    // Lighter navy
  static const Color bgTertiary = Color(0xFF2c2c66);     // Even lighter
  static const Color bgInput = Color(0xFF1e1e4a);        // Input fields
  static const Color bgOverlay = Color.fromARGB(217, 26, 26, 62);  // 85% opacity

  // Accent (Electric Blue)
  static const Color accentPrimary = Color(0xFF0066ff);  // Primary actions
  static const Color accentHover = Color(0xFF0052cc);    // Button hover
  static const Color accentSubtle = Color.fromARGB(31, 0, 102, 255);  // 12% opacity
  static const Color accentGlow = Color.fromARGB(64, 0, 102, 255);    // 25% opacity

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);    // Pure white
  static const Color textSecondary = Color(0xFFA0A0C0);  // Muted lavender
  static const Color textTertiary = Color(0xFF6B6B8D);   // Dimmed
  static const Color textInverse = Color(0xFF1a1a3e);    // On accent buttons

  // Severity
  static const Color severityLow = Color(0xFF22c55e);    // Green
  static const Color severityMedium = Color(0xFFf59e0b); // Amber
  static const Color severityHigh = Color(0xFFef4444);   // Red

  // Semantic
  static const Color success = Color(0xFF22c55e);
  static const Color warning = Color(0xFFf59e0b);
  static const Color error = Color(0xFFef4444);
  static const Color info = Color(0xFF0066ff);

  // Borders
  static const Color borderSubtle = Color.fromARGB(15, 255, 255, 255);  // 6%
  static const Color borderDefault = Color.fromARGB(26, 255, 255, 255); // 10%
  static const Color borderFocus = Color(0xFF0066ff);

  // Shadows
  static final List<BoxShadow> shadowCard = [
    BoxShadow(
      color: Colors.black.withOpacity(0.3),
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.2),
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];

  static final List<BoxShadow> shadowElevated = [
    BoxShadow(
      color: Colors.black.withOpacity(0.4),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static final List<BoxShadow> shadowDropdown = [
    BoxShadow(
      color: Colors.black.withOpacity(0.5),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];
}
```

### Typography
```dart
// lib/theme/typography.dart

class AppTypography {
  // Font families
  static const String fontFamily = 'Inter';
  static const String fontFamilyMono = 'Roboto Mono';

  // Text styles
  static final TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.02,
    color: AppColors.textPrimary,
  );

  static final TextStyle h2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -0.01,
    color: AppColors.textPrimary,
  );

  static final TextStyle h3 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static final TextStyle h4 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  static final TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.6,
    color: AppColors.textPrimary,
  );

  static final TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static final TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  static final TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.4,
    letterSpacing: 0.02,
    color: AppColors.textTertiary,
  );

  static final TextStyle kpiValue = TextStyle(
    fontFamily: fontFamilyMono,
    fontSize: 36,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: -0.02,
    color: AppColors.textPrimary,
  );

  static final TextStyle tableData = TextStyle(
    fontFamily: fontFamilyMono,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.textPrimary,
  );

  static final TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.0,
    letterSpacing: 0.01,
  );

  static final TextStyle navItem = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.5,
    color: AppColors.textSecondary,
  );

  static final TextStyle navItemActive = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.5,
    color: AppColors.textPrimary,
  );
}
```

### Spacing & Sizing
```dart
// lib/theme/spacing.dart

class AppSpacing {
  // Page layout
  static const double pageHorizontalPadding = 48;
  static const double pageVerticalPadding = 32;
  static const double contentMaxWidth = 1440;

  // Grid
  static const double gridColumns = 12;
  static const double gridGutter = 24;

  // Card spacing
  static const double cardPadding = 24;
  static const double cardBorderRadius = 8;

  // Component spacing
  static const double componentGap = 16;
  static const double sectionGap = 24;
  static const double majorSectionGap = 48;

  // Button
  static const double buttonHeight = 40;
  static const double buttonHeightSmall = 32;
  static const double buttonHeightLarge = 48;
  static const double buttonPaddingHorizontal = 24;
  static const double buttonPaddingHorizontalSmall = 16;
  static const double buttonPaddingHorizontalLarge = 32;

  // Input
  static const double inputHeight = 40;
  static const double inputPadding = 12;
  static const double inputBorderRadius = 8;

  // Sidebar
  static const double sidebarWidth = 240;
  static const double sidebarItemHeight = 44;
  static const double sidebarItemPadding = 16;

  // Border radius
  static const double borderRadiusSmall = 6;
  static const double borderRadiusDefault = 8;
  static const double borderRadiusLarge = 12;

  // Animation
  static const Duration transitionDefault = Duration(milliseconds: 150);
  static const Duration transitionSlow = Duration(milliseconds: 200);
  static const Duration skeletonShimmer = Duration(milliseconds: 1500);
}
```

---

## 2. CORE THEME SETUP

```dart
// lib/theme/app_theme.dart

import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgPrimary,
      
      // Primary color
      primaryColor: AppColors.accentPrimary,
      
      // Color scheme
      colorScheme: ColorScheme.dark(
        primary: AppColors.accentPrimary,
        secondary: AppColors.accentSecondary,
        background: AppColors.bgPrimary,
        surface: AppColors.bgSecondary,
        error: AppColors.error,
        onPrimary: AppColors.textInverse,
        onBackground: AppColors.textPrimary,
        onSurface: AppColors.textPrimary,
      ),
      
      // AppBar theme
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.bgSecondary,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.h2,
      ),
      
      // Button themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accentPrimary,
          foregroundColor: AppColors.textInverse,
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.buttonPaddingHorizontal,
            vertical: 0,
          ),
          minimumSize: Size(0, AppSpacing.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.borderRadiusDefault),
          ),
          elevation: 0,
          shadowColor: Colors.transparent,
          textStyle: AppTypography.button,
        ).copyWith(
          backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
            if (states.contains(MaterialState.hovered)) {
              return AppColors.accentHover;
            }
            if (states.contains(MaterialState.pressed)) {
              return AppColors.accentHover;
            }
            if (states.contains(MaterialState.disabled)) {
              return AppColors.accentPrimary.withOpacity(0.4);
            }
            return AppColors.accentPrimary;
          }),
        ),
      ),
      
      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgInput,
        hintStyle: AppTypography.body.copyWith(color: AppColors.textTertiary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.inputBorderRadius),
          borderSide: BorderSide(color: AppColors.borderDefault),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.inputBorderRadius),
          borderSide: BorderSide(color: AppColors.borderDefault),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.inputBorderRadius),
          borderSide: BorderSide(color: AppColors.accentPrimary, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.inputPadding,
          vertical: AppSpacing.inputPadding,
        ),
      ),
    );
  }
}
```

---

## 3. COMPONENT SPECIFICATIONS

### 3.1 Buttons

```dart
// lib/components/buttons/app_button.dart

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final ButtonVariant variant;
  final ButtonSize size;
  final Widget? leadingIcon;
  final bool isLoading;
  final bool isDisabled;

  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.default_,
    this.leadingIcon,
    this.isLoading = false,
    this.isDisabled = false,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

enum ButtonVariant { primary, secondary, ghost, danger }
enum ButtonSize { small, default_, large }

class _AppButtonState extends State<AppButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: _buildButton(),
    );
  }

  Widget _buildButton() {
    final isSmall = widget.size == ButtonSize.small;
    final isLarge = widget.size == ButtonSize.large;

    final height = isSmall
        ? AppSpacing.buttonHeightSmall
        : isLarge
            ? AppSpacing.buttonHeightLarge
            : AppSpacing.buttonHeight;

    final padding = isSmall
        ? AppSpacing.buttonPaddingHorizontalSmall
        : isLarge
            ? AppSpacing.buttonPaddingHorizontalLarge
            : AppSpacing.buttonPaddingHorizontal;

    switch (widget.variant) {
      case ButtonVariant.primary:
        return _buildPrimaryButton(height, padding);
      case ButtonVariant.secondary:
        return _buildSecondaryButton(height, padding);
      case ButtonVariant.ghost:
        return _buildGhostButton(height, padding);
      case ButtonVariant.danger:
        return _buildDangerButton(height, padding);
    }
  }

  Widget _buildPrimaryButton(double height, double padding) {
    return ElevatedButton(
      onPressed: widget.isDisabled || widget.isLoading ? null : widget.onPressed,
      style: ElevatedButton.styleFrom(
        minimumSize: Size(0, height),
        backgroundColor: _getPrimaryBgColor(),
        elevation: _isHovered && !widget.isDisabled ? 8 : 0,
        shadowColor: AppColors.accentGlow,
      ),
      child: _buildButtonContent(padding),
    );
  }

  Widget _buildSecondaryButton(double height, double padding) {
    return OutlinedButton(
      onPressed: widget.isDisabled || widget.isLoading ? null : widget.onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size(0, height),
        side: BorderSide(
          color: widget.isDisabled
              ? AppColors.accentPrimary.withOpacity(0.4)
              : AppColors.accentPrimary,
        ),
        backgroundColor: _isHovered && !widget.isDisabled
            ? AppColors.accentSubtle
            : Colors.transparent,
      ),
      child: _buildButtonContent(padding),
    );
  }

  Widget _buildGhostButton(double height, double padding) {
    return TextButton(
      onPressed: widget.isDisabled || widget.isLoading ? null : widget.onPressed,
      style: TextButton.styleFrom(
        minimumSize: Size(0, height),
        backgroundColor: _isHovered && !widget.isDisabled
            ? AppColors.bgTertiary
            : Colors.transparent,
      ),
      child: _buildButtonContent(padding),
    );
  }

  Widget _buildDangerButton(double height, double padding) {
    return OutlinedButton(
      onPressed: widget.isDisabled || widget.isLoading ? null : widget.onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size(0, height),
        side: BorderSide(color: AppColors.error),
        backgroundColor: _isHovered && !widget.isDisabled
            ? AppColors.error.withOpacity(0.1)
            : Colors.transparent,
      ),
      child: _buildButtonContent(padding, textColor: AppColors.error),
    );
  }

  Widget _buildButtonContent(double padding, {Color? textColor}) {
    if (widget.isLoading) {
      return SizedBox(
        height: 20,
        width: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            textColor ?? AppColors.textInverse,
          ),
        ),
      );
    }

    if (widget.leadingIcon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          widget.leadingIcon!,
          SizedBox(width: 8),
          Text(
            widget.label,
            style: AppTypography.button.copyWith(
              color: textColor ?? AppColors.textInverse,
            ),
          ),
        ],
      );
    }

    return Text(
      widget.label,
      style: AppTypography.button.copyWith(
        color: textColor ?? AppColors.textInverse,
      ),
    );
  }

  Color _getPrimaryBgColor() {
    if (widget.isDisabled) return AppColors.accentPrimary.withOpacity(0.4);
    if (_isHovered) return AppColors.accentHover;
    return AppColors.accentPrimary;
  }
}
```

### 3.2 Skeleton Loader

```dart
// lib/components/shared/skeleton_loader.dart

class SkeletonLoader extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  final ShapeType shapeType;

  const SkeletonLoader({
    this.width = double.infinity,
    this.height = 20,
    this.borderRadius = 8,
    this.shapeType = ShapeType.rectangle,
  });

  @override
  State<SkeletonLoader> createState() => _SkeletonLoaderState();
}

enum ShapeType { rectangle, circle, avatar }

class _SkeletonLoaderState extends State<SkeletonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppSpacing.skeletonShimmer,
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            final shimmerGradient = LinearGradient(
              begin: Alignment(-1.0, 0),
              end: Alignment(1.0, 0),
              stops: [0, 0.5, 1],
              colors: [
                AppColors.bgTertiary,
                AppColors.borderDefault.withOpacity(0.3),
                AppColors.bgTertiary,
              ],
              transform: _SlidingGradientTransform(
                slidePercent: _controller.value,
              ),
            );
            return shimmerGradient.createShader(bounds);
          },
          child: _buildShape(),
        );
      },
    );
  }

  Widget _buildShape() {
    switch (widget.shapeType) {
      case ShapeType.rectangle:
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: AppColors.bgTertiary,
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        );
      case ShapeType.circle:
        return Container(
          width: widget.height,
          height: widget.height,
          decoration: BoxDecoration(
            color: AppColors.bgTertiary,
            shape: BoxShape.circle,
          ),
        );
      case ShapeType.avatar:
        return Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.bgTertiary,
            shape: BoxShape.circle,
          ),
        );
    }
  }
}

class _SlidingGradientTransform extends GradientTransform {
  final double slidePercent;

  _SlidingGradientTransform({required this.slidePercent});

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(
      bounds.width * slidePercent * 2 - bounds.width,
      0,
      0,
    );
  }
}
```

### 3.3 KPI Card

```dart
// lib/components/dashboard/kpi_card.dart

class KPICard extends StatelessWidget {
  final String label;
  final String value;
  final Widget icon;
  final String? trend;
  final bool isTrendPositive;
  final bool isLoading;

  const KPICard({
    required this.label,
    required this.value,
    required this.icon,
    this.trend,
    this.isTrendPositive = true,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        border: Border.all(color: AppColors.borderSubtle),
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusDefault),
        boxShadow: AppColors.shadowCard,
      ),
      child: isLoading
          ? _buildSkeleton()
          : _buildContent(),
    );
  }

  Widget _buildSkeleton() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SkeletonLoader(height: 16, width: 100),
        SizedBox(height: AppSpacing.componentGap),
        SkeletonLoader(height: 40, width: 150),
        SizedBox(height: AppSpacing.componentGap),
        SkeletonLoader(height: 16, width: 120),
      ],
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconTheme(
              data: IconThemeData(color: AppColors.accentPrimary, size: 24),
              child: icon,
            ),
            SizedBox(width: 8),
            Text(
              label,
              style: AppTypography.caption,
            ),
          ],
        ),
        SizedBox(height: AppSpacing.componentGap),
        Text(
          value,
          style: AppTypography.kpiValue,
        ),
        if (trend != null) ...[
          SizedBox(height: AppSpacing.componentGap),
          Row(
            children: [
              Icon(
                isTrendPositive ? Icons.trending_up : Icons.trending_down,
                color: isTrendPositive
                    ? AppColors.severityLow
                    : AppColors.severityHigh,
                size: 16,
              ),
              SizedBox(width: 4),
              Text(
                trend!,
                style: AppTypography.body.copyWith(
                  color: isTrendPositive
                      ? AppColors.severityLow
                      : AppColors.severityHigh,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
```

### 3.4 Severity Badge

```dart
// lib/components/shared/severity_badge.dart

class SeverityBadge extends StatelessWidget {
  final SeverityLevel severity;
  final double? fontSize;

  const SeverityBadge({
    required this.severity,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor) = _getColors();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        severity.name.toUpperCase(),
        style: AppTypography.button.copyWith(
          color: textColor,
          fontSize: fontSize ?? 12,
        ),
      ),
    );
  }

  (Color, Color) _getColors() {
    switch (severity) {
      case SeverityLevel.low:
        return (
          AppColors.severityLow.withOpacity(0.15),
          AppColors.severityLow,
        );
      case SeverityLevel.medium:
        return (
          AppColors.severityMedium.withOpacity(0.15),
          AppColors.severityMedium,
        );
      case SeverityLevel.high:
        return (
          AppColors.severityHigh.withOpacity(0.15),
          AppColors.severityHigh,
        );
    }
  }
}

enum SeverityLevel { low, medium, high }
```

---

## 4. PAGE SPECIFICATIONS

### 4.1 Camera Screen (Inference Page)

```
┌─────────────────────────────────────────────────────────────┐
│ 🔙 Pothole Detection                          ⚙️  ≡ (menu)  │ ← AppBar
├────────────────────────┬──────────────────────────────────┤
│                        │                                  │
│                        │  [Camera Feed - Full Screen]     │
│  Input Panel           │                                  │
│  (240px fixed)         │  ┌──────────────────────────┐    │
│                        │  │  Live Camera Preview     │    │
│  ◆ Image               │  │  (480x480 or 640x640)    │    │
│  ◎ Video              │  │                          │    │
│  ◉ Stream             │  └──────────────────────────┘    │
│                        │                                  │
│  ▬▬▬▬▬▬▬▬▬▬▬          │  📍 33.6844, 73.0479            │
│                        │  Speed: 35.5 km/h                │
│  Confidence           │  Heading: 120°                    │
│  Slider ▮▮▮▮▮        │                                  │
│  └─ 25%               │                                  │
│                        │                                  │
│  IoU Threshold        │  ┌──────────────────────────┐    │
│  Slider ▮▮▮▮▮▮       │  │ 🔴 RECORDING  [STOP]   │    │
│  └─ 45%               │  │ Detections: 7          │    │
│                        │  └──────────────────────────┘    │
│  ┌──────────────────┐ │                                  │
│  │  DETECT POTHOLES │ │                                  │
│  │  ▶                │ │                                  │
│  └──────────────────┘ │                                  │
│                        │                                  │
└────────────────────────┴──────────────────────────────────┘
```

**Left Panel Specification:**
- Width: `240px` fixed
- Background: `bgSecondary`
- Padding: `24px`

**Tab Switcher (Top):**
- 3 pill-style tabs: "Image", "Video", "Stream"
- Active: `bgColor: accentPrimary`, `textColor: textInverse`
- Inactive: `bgColor: transparent`, `textColor: textSecondary`
- Hover: `textColor: textPrimary`
- Transition: 150ms ease

**Sliders:**
- Label + current value (Roboto Mono)
- Radix-style track (4px height, `borderDefault` color)
- Thumb: 20px circle, white with `accentPrimary` border
- Min/Max: 0.10–0.95 (confidence), 0.20–0.80 (IoU)

**Detect Button:**
- Full width, Primary variant, Large size
- Leading icon: Lucide `Play`
- Hover: Elevation 8, slide up 1px
- Loading: Shows spinner, disabled

**Right Panel (Results):**
- Camera feed preview: Full screen, aspect ratio 480:640
- Location display: GPS coords, speed, heading (Roboto Mono)
- Recording indicator: Red dot animation, detection counter
- Status bar (bottom): Currently recording or idle state

**Empty State (Before first capture):**
- Centered on right panel
- Icon: Lucide `scan-line`, 64px, `textTertiary`
- Text: "Upload an image and run detection"
- Subtext: "Results will appear here"

**States:**
- Loading: Skeleton rect matching camera dimensions
- Recording: Live camera feed with FPS counter badge
- Error: Toast + retry button

---

### 4.2 Results Canvas (After Inference)

```
┌────────────────────────────────────────────────────────────┐
│ [Original Image with Mask Overlay]                         │
│                                                            │
│ ┌──────────────────────────────────────────┐              │
│ │ [Photo/Video Frame]                      │              │
│ │  ┌─────────────────┐                     │              │
│ │  │ Detected area   │  ← Semi-transparent │              │
│ │  │ with contours   │     blue mask       │              │
│ │  │ (89% conf)      │                     │              │
│ │  └─────────────────┘                     │              │
│ │         ▲                                 │              │
│ │    Blue contour                          │              │
│ │    Confidence pill                       │              │
│ └──────────────────────────────────────────┘              │
│                                                            │
├────────────────────────────────────────────────────────────┤
│ 3 potholes detected · 42ms · Avg confidence: 89.2%       │
│ (Summary bar)                                              │
├────────────────────────────────────────────────────────────┤
│ Detections                                                 │
│ ┌─────────┬────────────┬──────────┬──────────┐            │
│ │  #      │ Confidence │ Area %   │ Severity │            │
│ ├─────────┼────────────┼──────────┼──────────┤            │
│ │  1      │    92%     │   3.2%   │ MEDIUM   │            │
│ │  2      │    87%     │   1.8%   │ LOW      │            │
│ │  3      │    84%     │   2.4%   │ MEDIUM   │            │
│ └─────────┴────────────┴──────────┴──────────┘            │
│                                                            │
│ [Download] [Export JSON] [Export CSV] [Save to History]  │
└────────────────────────────────────────────────────────────┘
```

**Canvas Area:**
- Width: Full right panel
- Height: Auto (maintain aspect ratio)
- Border: `borderRadius: 8px`
- Overflow: Hidden

**Mask Rendering:**
- Semi-transparent fill: `accentPrimary` at 30% opacity
- Solid contour stroke: 2px `accentPrimary`
- Hover on detection: Brighten mask, show tooltip with confidence

**Summary Bar:**
- `bgColor: bgSecondary`, `padding: 16px 20px`, `borderRadius: 8px`
- Font: Inter 14px regular, values in Roboto Mono
- Content: "X potholes detected · Yms · Avg confidence: Z%"

**Detection Table:**
- Columns: # (index), Confidence (%), Area (%), Severity (badge)
- Font: Roboto Mono 14px
- Cell padding: 12px 16px
- Row hover: Highlights corresponding mask on canvas

**Action Bar:**
- Right-aligned, gap: 12px
- Buttons: "Download Image" (Secondary), "Export JSON" (Ghost), "Export CSV" (Ghost), "Save to History" (Primary)
- Icons: Lucide icons (download, file-text, table, save)

---

### 4.3 Map Screen

```
┌────────────────────────────────────────────────────────────┐
│ Road Anomaly Map                          [OSM] [Maps] ⋮   │ ← AppBar with map toggle
├────────────────────────────────────────────────────────────┤
│                                                            │
│  [Leaflet / Google Maps - Full Screen]                   │
│                                                            │
│  ◉ Blue dot (current location, updates every 2s)         │
│  ● Red pin (High severity, 92% confidence)               │
│  ● Orange pin (Medium severity, 87%)                     │
│  ● Yellow pin (Low severity, 75%)                        │
│                                                            │
│  Click pin:                                               │
│  ┌──────────────────┐                                    │
│  │ [Thumbnail]      │                                    │
│  │ High Pothole     │                                    │
│  │ Confidence: 92%  │                                    │
│  │ Detected: 2h ago │                                    │
│  │ [Mark as Fixed]  │                                    │
│  └──────────────────┘                                    │
│                                                            │
│                      ┌─────────────────┐                 │
│                      │ 127 potholes    │                 │
│                      │ 12 critical     │                 │
│                      └─────────────────┘ (top-right)     │
│                                                            │
└────────────────────────────────────────────────────────────┘
```

**Map Container:**
- Full screen minus AppBar
- OSM (free) or Google Maps (API-based)

**Markers:**
- User location: Blue marker (Lucide `map-pin` or custom)
- High severity: Red pin (SVG), opacity 1.0
- Medium severity: Orange pin, opacity 0.8
- Low severity: Yellow pin, opacity 0.7
- Hover: Slightly enlarged, shadow increases

**Popup (On Marker Click):**
- Card style: `bgColor: bgSecondary`, `padding: 12px`, `borderRadius: 8px`
- Thumbnail: 100px height, `borderRadius: 4px`, `objectFit: cover`
- Content: Type, confidence, timestamp (12px, relative time: "2h ago")
- Action: "Mark as Fixed" button (Secondary)

**Stats Overlay (Top-right):**
- Position: `absolute`, top: 20px, right: 20px
- Card: `bgColor: white`, `padding: 16px`, `borderRadius: 8px`, `shadow: shadowElevated`
- Content: Total detections (bold) + breakdown by severity
- Font: Inter, numbers in Roboto Mono

**Map Toggle (AppBar):**
- Two buttons: "OpenStreetMap", "Google Maps"
- Active: `bgColor: accentSubtle`, `textColor: textPrimary`
- Inactive: `bgColor: transparent`, `textColor: textSecondary`

---

### 4.4 History Page

```
┌────────────────────────────────────────────────────────────┐
│ Inference History                         Search... [Filters]│ ← Header + search
├────────────────────────────────────────────────────────────┤
│                                                            │
│ Filter Bar: [All Types ▾] [All Severity ▾] [Date Range]  │
│                                                            │
│ ┌────┬──────────┬──────────┬─────────────┬─────┬────────┐│
│ │ □  │ Thumb    │ Filename │ Date        │ #   │ Status ││
│ ├────┼──────────┼──────────┼─────────────┼─────┼────────┤│
│ │ □  │[img]     │road_01   │May 16, 2:34 │ 3   │●●●     ││
│ │ □  │[img]     │road_02   │May 15, 9:12 │ 1   │●       ││
│ │ □  │[video]   │scan_3    │May 14, 4:50 │ 7   │●●●●   ││
│ │ □  │[img]     │main_st   │May 13, 1:22 │ 2   │●●      ││
│ └────┴──────────┴──────────┴─────────────┴─────┴────────┘│
│                                                            │
│                    ← 1  2  3 ... 12 →                     │
│              Showing 1–10 of 118 results                  │
│                                                            │
│ Bulk actions (when selected):                            │
│ [Delete Selected] [Export Selected]                       │
│                                                            │
└────────────────────────────────────────────────────────────┘
```

**Header:**
- H1: "Inference History"
- Subtitle: "Browse and manage past analyses"

**Search & Filter Bar:**
- Search input: 320px width, leading search icon, placeholder "Search by filename..."
- Dropdowns: Source type, Severity, Date range
- Active filter indicator: Pill badge showing count
- "Clear filters" ghost button (only visible when filters active)

**Data Table:**
- Full-width card
- Columns: Checkbox, Thumbnail (40px), Filename, Source Type, Date (relative), Potholes (count), Avg Confidence, Severity (badge), Actions (⋮ menu)
- Row hover: `bgColor: bgTertiary`, smooth 150ms transition
- Selected row: `bgColor: accentSubtle`, left border 3px `accentPrimary`
- Checkbox: Radix/Material checkbox

**Table Header:**
- `bgColor: bgTertiary`
- Font: caption style (12px, uppercase, `textTertiary`)
- `letterSpacing: 0.05em`
- Sticky at top (optional, not required)

**Actions Menu (⋮):**
- Click dropdown:
  - "View Details" → Navigate to result detail
  - "Download" → Save image/data
  - "Delete" → Confirm & delete

**Bulk Actions Bar:**
- Appears when ≥1 checkbox selected
- Position: Sticky at bottom
- Content: Checkbox count + "Delete Selected" (Danger) + "Export Selected" (Secondary)
- Background: `bgSecondary` with top border

**Pagination:**
- Bottom of table
- Style: Pill-shaped page numbers, active page with `bgColor: accentPrimary`
- Text: "Showing X–Y of Z results"
- Previous/Next arrows (disabled if at boundary)

**Empty State:**
- Centered in table area
- Icon: Lucide `folder-open`, 64px, `textTertiary`
- Heading: "No inference history"
- Subtext: "Completed analyses will appear here"
- CTA: "Go to Inference" button → Navigate to camera screen

**No Search Results State:**
- Icon: Lucide `search`, 64px, `textTertiary`
- Text: "No results match your filters"
- Subtext: "Try adjusting your search terms"
- CTA: "Clear all filters" ghost button

---

## 5. NAVIGATION STRUCTURE

```dart
// lib/navigation/app_router.dart

class AppRouter {
  static final routes = [
    // Bottom navigation destinations
    BottomNavRoute(
      label: 'Capture',
      icon: Icons.camera,
      path: '/camera',
      builder: (_) => CameraScreen(),
    ),
    BottomNavRoute(
      label: 'Map',
      icon: Icons.map,
      path: '/map',
      builder: (_) => MapScreen(),
    ),
    BottomNavRoute(
      label: 'History',
      icon: Icons.history,
      path: '/history',
      builder: (_) => HistoryScreen(),
    ),
    
    // Modals (overlays)
    ModalRoute(
      path: '/settings',
      builder: (_) => SettingsDialog(),
    ),
  ];
}

// Navigation via GoRouter or Navigator
```

**Navigation Pattern:**
- Bottom navigation bar with 3 tabs: Capture, Map, History
- Tap to switch screens
- State preserved (use IndexedStack or similar)
- Modals (Settings) as overlays, don't affect tab state

---

## 6. STATE MANAGEMENT

```dart
// lib/store/app_store.dart (using Riverpod or similar)

final detectorProvider = StateNotifierProvider<DetectorNotifier, DetectorState>((ref) {
  return DetectorNotifier();
});

final gpsProvider = StreamProvider<LocationData>((ref) {
  return GPSService().locationStream;
});

final cameraProvider = StateNotifierProvider<CameraNotifier, CameraState>((ref) {
  return CameraNotifier();
});

final anomaliesProvider = StateNotifierProvider<AnomaliesNotifier, List<Anomaly>>((ref) {
  return AnomaliesNotifier();
});

final detectionCountProvider = Provider<int>((ref) {
  return ref.watch(anomaliesProvider).length;
});

final anomaliesByStatusProvider = Provider<Map<String, int>>((ref) {
  final anomalies = ref.watch(anomaliesProvider);
  final counts = <String, int>{};
  for (final anomaly in anomalies) {
    counts[anomaly.status] = (counts[anomaly.status] ?? 0) + 1;
  }
  return counts;
});
```

**State Classes:**
```dart
class CameraState {
  final bool isRecording;
  final Uint8List? currentFrame;
  final int detectionCount;
  final CameraStatus status;
}

class Anomaly {
  final String id;
  final String detectionType;
  final double confidence;
  final double latitude;
  final double longitude;
  final String timestamp;
  final String status; // pending, inspected, fixed
  final String? photoPath;
}
```

---

## 7. IMPLEMENTATION CHECKLIST

### Phase 1 — Foundation (Day 1–2)
- [ ] Set up Flutter project with dependencies (camera, geolocator, google_maps_flutter, sqflite)
- [ ] Create design tokens (colors, typography, spacing)
- [ ] Build app theme with Material 3
- [ ] Create base layouts (AppScaffold with bottom nav)
- [ ] Set up state management (Riverpod/Provider)

### Phase 2 — Shared Components (Day 2–3)
- [ ] AppButton (all variants: primary, secondary, ghost, danger)
- [ ] SkeletonLoader with shimmer animation
- [ ] KPICard with skeleton state
- [ ] SeverityBadge with color logic
- [ ] SearchFilterBar
- [ ] CustomAppBar with actions

### Phase 3 — Screens (Day 3–5)
- [ ] Camera screen (layout + input controls)
- [ ] Result canvas (image + mask rendering)
- [ ] Map screen (Leaflet/Google Maps integration)
- [ ] History screen (data table with filters)
- [ ] Empty & loading states for all screens

### Phase 4 — Integration (Day 5–6)
- [ ] Connect to inference API (POST /api/infer)
- [ ] WebSocket for camera stream
- [ ] SQLite database queries
- [ ] Navigation & state flow
- [ ] Error handling & toasts

### Phase 5 — Polish (Day 6–7)
- [ ] Animations (transitions, hover states, skeleton shimmer)
- [ ] Responsive design (tablet/desktop layouts)
- [ ] Accessibility (focus rings, ARIA labels)
- [ ] Performance optimization (image caching, lazy loading)
- [ ] Testing (unit + widget tests)

---

## 8. KEY IMPLEMENTATION NOTES

### Canvas Rendering
```dart
// For drawing masks on image
class MaskCanvas extends CustomPainter {
  final Uint8List imageBytes;
  final List<Anomaly> detections;
  final Size imageSize;

  @override
  void paint(Canvas canvas, Size size) {
    // Draw image
    final image = decodeImage(imageBytes);
    canvas.drawImage(image, Offset.zero);

    // Draw masks
    for (final anomaly in detections) {
      // Semi-transparent fill
      final fillPaint = Paint()
        ..color = AppColors.accentPrimary.withOpacity(0.3)
        ..style = PaintingStyle.fill;

      // Contour stroke
      final strokePaint = Paint()
        ..color = AppColors.accentPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      // Draw polygon/contour based on mask data
      // ... (polygon drawing logic)
    }
  }

  @override
  bool shouldRepaint(MaskCanvas oldDelegate) => true;
}
```

### GPS Location Precision
```dart
// For marker clustering on map
final delta = radiusKm / 111.0; // 1 degree ≈ 111km
final nearby = anomalies.where((a) =>
  a.latitude >= lat - delta && a.latitude <= lat + delta &&
  a.longitude >= lon - delta && a.longitude <= lon + delta
).toList();
```

### Deduplication
```dart
// Basic clustering (DBSCAN would be better, but overkill for mobile)
List<Anomaly> deduplicateNearby(List<Anomaly> anomalies, {double radiusM = 10}) {
  final deduped = <Anomaly>[];
  final seen = <String>{};

  for (final anomaly in anomalies.sorted((a, b) => b.confidence.compareTo(a.confidence))) {
    if (seen.contains(anomaly.id)) continue;

    deduped.add(anomaly);
    seen.add(anomaly.id);

    // Mark nearby ones as seen (keep highest confidence)
    final radiusDegrees = radiusM / 111000; // meters to degrees
    for (final other in anomalies) {
      if ((other.latitude - anomaly.latitude).abs() < radiusDegrees &&
          (other.longitude - anomaly.longitude).abs() < radiusDegrees) {
        seen.add(other.id);
      }
    }
  }

  return deduped;
}
```

---

## 9. TESTING STRATEGY

### Widget Tests
```dart
testWidgets('AppButton renders with correct colors', (WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: AppButton(
          label: 'Test',
          onPressed: () {},
          variant: ButtonVariant.primary,
        ),
      ),
    ),
  );

  expect(find.byType(AppButton), findsOneWidget);
  expect(find.text('Test'), findsOneWidget);
});

testWidgets('KPICard shows skeleton when loading', (WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: KPICard(
          label: 'Total',
          value: '1,247',
          icon: Icon(Icons.activity),
          isLoading: true,
        ),
      ),
    ),
  );

  expect(find.byType(SkeletonLoader), findsWidgets);
});
```

---

## 10. DELIVERABLES

After implementation, you should have:

1. ✅ **Fully functional Flutter app** with 3 main screens
2. ✅ **Real-time camera capture** with GPS sync
3. ✅ **Detection results visualization** with masks + contours
4. ✅ **Interactive map** showing all detected anomalies
5. ✅ **Local SQLite database** storing all results
6. ✅ **Responsive UI** for phone-sized screens
7. ✅ **Smooth animations & transitions** (150ms default)
8. ✅ **Empty & loading states** for all data-fetching scenarios
9. ✅ **Dark theme only** (navy + electric blue)
10. ✅ **Professional, polished UX** ready for field deployment

---

**Total estimated time: 1–2 weeks depending on experience with Flutter & APIs.**

Start with Phase 1 (foundation), then move systematically through phases.
