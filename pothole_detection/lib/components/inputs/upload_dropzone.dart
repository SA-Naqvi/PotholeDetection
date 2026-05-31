import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme/colors.dart';
import '../../theme/typography.dart';
import '../../theme/spacing.dart';
import '../../utils/platform_image.dart';

class UploadDropzone extends StatefulWidget {
  final String acceptLabel;
  final ValueChanged<String> onFilePicked;
  final String? currentFilePath;
  final VoidCallback? onRemove;

  const UploadDropzone({
    super.key,
    this.acceptLabel = 'JPG, PNG, WebP — max 10MB',
    required this.onFilePicked,
    this.currentFilePath,
    this.onRemove,
  });

  @override
  State<UploadDropzone> createState() => _UploadDropzoneState();
}

class _UploadDropzoneState extends State<UploadDropzone> {
  bool _isHovered = false;
  final _picker = ImagePicker();

  Future<void> _pick() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file != null) widget.onFilePicked(file.path);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.currentFilePath != null) {
      return _PreviewTile(
        path: widget.currentFilePath!,
        onRemove: widget.onRemove ?? _pick,
      );
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _pick,
        child: AnimatedContainer(
          duration: AppSpacing.transitionDefault,
          height: 180,
          decoration: BoxDecoration(
            color: _isHovered ? AppColors.accentSubtle : AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(AppSpacing.borderRadiusLarge),
            border: Border.all(
              color: _isHovered ? AppColors.accentPrimary : AppColors.borderDefault,
              width: 1.5,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: AppColors.accentPrimary.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    )
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    )
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isHovered ? AppColors.bgSecondary : AppColors.accentSubtle,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_upload_rounded,
                  size: 32,
                  color: AppColors.accentPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Tap to browse library',
                style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                widget.acceptLabel,
                style: AppTypography.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewTile extends StatelessWidget {
  final String path;
  final VoidCallback onRemove;

  const _PreviewTile({required this.path, required this.onRemove});

  String get _filename => pathBasename(path);

  @override
  Widget build(BuildContext context) {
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
            child: pathImage(path, height: 140, width: double.infinity),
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
                    _filename,
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                  onPressed: onRemove,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Remove Image',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
