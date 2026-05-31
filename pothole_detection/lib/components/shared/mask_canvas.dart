import '../../utils/platform_image.dart';
import 'package:flutter/material.dart';
import '../../models/detection_state.dart';
import '../../theme/colors.dart';
import '../../theme/typography.dart';

/// Renders detection bounding boxes and confidence labels over an image.
class MaskCanvas extends StatelessWidget {
  final String imagePath;
  final List<DetectionItem> detections;
  final double imageWidth;
  final double imageHeight;

  const MaskCanvas({
    super.key,
    required this.imagePath,
    required this.detections,
    required this.imageWidth,
    required this.imageHeight,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final displayWidth = constraints.maxWidth;
        final displayHeight = constraints.maxHeight;

        return Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: pathImage(imagePath, width: displayWidth, height: displayHeight),
            ),
            if (detections.isNotEmpty)
              Positioned.fill(
                child: CustomPaint(
                  painter: _DetectionPainter(
                    detections: detections,
                    displayWidth: displayWidth,
                    displayHeight: displayHeight,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DetectionPainter extends CustomPainter {
  final List<DetectionItem> detections;
  final double displayWidth;
  final double displayHeight;

  _DetectionPainter({
    required this.detections,
    required this.displayWidth,
    required this.displayHeight,
  });

  Color _colorForIndex(int index) {
    const colors = [
      AppColors.accentPrimary,
      AppColors.severityMedium,
      AppColors.severityHigh,
      AppColors.severityLow,
    ];
    return colors[index % colors.length];
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final det in detections) {
      final bbox = det.bbox;
      final color = _colorForIndex(det.index - 1);

      Rect rect;
      if (bbox != null && bbox.length == 4) {
        // bbox is normalized [x_center, y_center, width, height]
        final cx = bbox[0] * size.width;
        final cy = bbox[1] * size.height;
        final w = bbox[2] * size.width;
        final h = bbox[3] * size.height;
        rect = Rect.fromCenter(center: Offset(cx, cy), width: w, height: h);
      } else {
        // Fallback: draw a placeholder box in the detection area
        final i = (det.index - 1) % 4;
        final col = i % 2;
        final row = i ~/ 2;
        final w = size.width * 0.35;
        final h = size.height * 0.30;
        rect = Rect.fromLTWH(
          col * size.width * 0.5 + size.width * 0.08,
          row * size.height * 0.5 + size.height * 0.10,
          w,
          h,
        );
      }

      // Semi-transparent fill
      canvas.drawRect(
        rect,
        Paint()
          ..color = color.withValues(alpha: 0.18)
          ..style = PaintingStyle.fill,
      );

      // Solid border
      canvas.drawRect(
        rect,
        Paint()
          ..color = color
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke,
      );

      // Confidence label pill
      _drawLabel(canvas, rect, det, color);
    }
  }

  void _drawLabel(Canvas canvas, Rect rect, DetectionItem det, Color color) {
    final label = '${(det.confidence * 100).toStringAsFixed(0)}%';
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: AppTypography.caption.copyWith(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    const hPad = 6.0;
    const vPad = 3.0;
    final pillW = tp.width + hPad * 2;
    final pillH = tp.height + vPad * 2;

    final pillLeft = rect.left.clamp(0.0, double.infinity);
    final pillTop = (rect.top - pillH - 2).clamp(0.0, double.infinity);
    final pillRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(pillLeft, pillTop, pillW, pillH),
      const Radius.circular(4),
    );

    canvas.drawRRect(
      pillRect,
      Paint()..color = color.withValues(alpha: 0.85),
    );
    tp.paint(canvas, Offset(pillLeft + hPad, pillTop + vPad));
  }

  @override
  bool shouldRepaint(_DetectionPainter oldDelegate) =>
      oldDelegate.detections != detections;
}
