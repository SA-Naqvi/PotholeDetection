import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/spacing.dart';

class SkeletonLoader extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  final bool isCircle;

  const SkeletonLoader({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = AppSpacing.borderRadiusDefault,
    this.isCircle = false,
  });

  const SkeletonLoader.circle({super.key, required double size})
      : width = size,
        height = size,
        borderRadius = size / 2,
        isCircle = true;

  @override
  State<SkeletonLoader> createState() => _SkeletonLoaderState();
}

class _SkeletonLoaderState extends State<SkeletonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppSpacing.skeletonShimmer,
    )..repeat();
    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.isCircle
                ? null
                : BorderRadius.circular(widget.borderRadius),
            shape: widget.isCircle ? BoxShape.circle : BoxShape.rectangle,
            gradient: LinearGradient(
              begin: Alignment(_animation.value - 1, 0),
              end: Alignment(_animation.value + 1, 0),
              colors: const [
                AppColors.bgTertiary,
                Color(0xFF3a3a7a),
                AppColors.bgTertiary,
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}

class SkeletonBlock extends StatelessWidget {
  final List<SkeletonRow> rows;

  const SkeletonBlock({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows.map((r) => Padding(
        padding: EdgeInsets.only(bottom: r.gap),
        child: SkeletonLoader(
          width: r.width,
          height: r.height,
          borderRadius: r.borderRadius,
        ),
      )).toList(),
    );
  }
}

class SkeletonRow {
  final double width;
  final double height;
  final double borderRadius;
  final double gap;

  const SkeletonRow({
    required this.width,
    this.height = 16,
    this.borderRadius = AppSpacing.borderRadiusDefault,
    this.gap = 12,
  });
}
