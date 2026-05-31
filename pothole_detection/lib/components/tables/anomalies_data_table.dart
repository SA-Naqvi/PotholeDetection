import 'package:flutter/material.dart';
import '../../utils/platform_image.dart';
import 'package:intl/intl.dart';
import '../../models/anomaly.dart';
import '../../theme/colors.dart';
import '../../theme/typography.dart';
import '../../theme/spacing.dart';
import '../shared/severity_badge.dart';

/// Reusable data table for displaying anomaly records.
class AnomaliesDataTable extends StatelessWidget {
  final List<Anomaly> rows;
  final Set<String> selectedIds;
  final bool allSelected;
  final ValueChanged<bool> onSelectAll;
  final void Function(String id, bool selected) onSelectRow;
  final ValueChanged<String> onDelete;

  const AnomaliesDataTable({
    super.key,
    required this.rows,
    required this.selectedIds,
    required this.allSelected,
    required this.onSelectAll,
    required this.onSelectRow,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: AppColors.shadowCard,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            _Header(allSelected: allSelected, onSelectAll: onSelectAll),
            ...rows.map((r) => _Row(
                  anomaly: r,
                  selected: selectedIds.contains(r.id),
                  onSelect: (v) => onSelectRow(r.id, v),
                  onDelete: () => onDelete(r.id),
                )),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final bool allSelected;
  final ValueChanged<bool> onSelectAll;

  const _Header({required this.allSelected, required this.onSelectAll});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 640;
        if (isMobile) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: AppColors.bgTertiary,
            child: Row(
              children: [
                SizedBox(
                  width: 32,
                  child: Checkbox(
                    value: allSelected,
                    onChanged: (v) => onSelectAll(v ?? false),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'SELECT ALL',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          );
        }
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: AppColors.bgTertiary,
          child: Row(
            children: [
              SizedBox(
                width: 32,
                child: Checkbox(
                  value: allSelected,
                  onChanged: (v) => onSelectAll(v ?? false),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(flex: 3, child: _HeadCell('Record')),
              Expanded(flex: 2, child: _HeadCell('Date')),
              Expanded(flex: 1, child: _HeadCell('Qty')),
              Expanded(flex: 2, child: _HeadCell('Severity')),
              Expanded(flex: 2, child: _HeadCell('Status')),
              const SizedBox(width: 40),
            ],
          ),
        );
      },
    );
  }
}

class _HeadCell extends StatelessWidget {
  final String text;
  const _HeadCell(this.text);

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: AppTypography.caption.copyWith(fontWeight: FontWeight.w700));
}

class _Row extends StatefulWidget {
  final Anomaly anomaly;
  final bool selected;
  final ValueChanged<bool> onSelect;
  final VoidCallback onDelete;

  const _Row({
    required this.anomaly,
    required this.selected,
    required this.onSelect,
    required this.onDelete,
  });

  @override
  State<_Row> createState() => _RowState();
}

class _RowState extends State<_Row> {
  bool _hovered = false;

  String _relativeTime(String iso) {
    try {
      final dt = DateTime.parse(iso);
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays < 7) return '${diff.inDays}d ago';
      return DateFormat('MMM d').format(dt);
    } catch (e) {
      return '—';
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 640;
        if (isMobile) {
          return _buildMobileCard(context);
        }
        return _buildDesktopRow(context);
      },
    );
  }

  Widget _buildMobileCard(BuildContext context) {
    final a = widget.anomaly;
    Color bg = Colors.transparent;
    if (widget.selected) {
      bg = AppColors.accentSubtle;
    } else if (_hovered) {
      bg = AppColors.bgTertiary.withValues(alpha: 0.4);
    }
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: AppSpacing.transitionDefault,
        decoration: BoxDecoration(
          color: bg,
          border: Border(
            left: BorderSide(
              color: widget.selected ? AppColors.accentPrimary : Colors.transparent,
              width: 3,
            ),
            bottom: const BorderSide(color: AppColors.borderSubtle),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 32,
              child: Checkbox(
                value: widget.selected,
                onChanged: (v) => widget.onSelect(v ?? false),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.bgTertiary,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: a.photoPath != null && fileExistsSync(a.photoPath!)
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: pathImage(a.photoPath!, fit: BoxFit.cover),
                    )
                  : const Icon(Icons.image_outlined, size: 20, color: AppColors.textTertiary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    a.filename ?? a.detectionType,
                    style: AppTypography.body.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_relativeTime(a.createdAt)} · Qty: 1',
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary, fontSize: 11),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      SeverityBadge(severity: a.severity, compact: true),
                      const SizedBox(width: 6),
                      StatusBadge(status: a.status),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 40,
              child: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, size: 18, color: AppColors.textTertiary),
                color: AppColors.bgSecondary,
                onSelected: (v) {
                  if (v == 'delete') widget.onDelete();
                },
                itemBuilder: (ctx) => [
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(children: [
                      const Icon(Icons.delete_outline_rounded, size: 16, color: AppColors.error),
                      const SizedBox(width: 8),
                      Text('Delete', style: AppTypography.body.copyWith(color: AppColors.error, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopRow(BuildContext context) {
    final a = widget.anomaly;
    Color bg;
    if (widget.selected) {
      bg = AppColors.accentSubtle;
    } else if (_hovered) {
      bg = AppColors.bgTertiary.withValues(alpha: 0.4);
    } else {
      bg = Colors.transparent;
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: AppSpacing.transitionDefault,
        decoration: BoxDecoration(
          color: bg,
          border: Border(
            left: BorderSide(
              color: widget.selected ? AppColors.accentPrimary : Colors.transparent,
              width: 3,
            ),
            bottom: const BorderSide(color: AppColors.borderSubtle),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 32,
              child: Checkbox(
                value: widget.selected,
                onChanged: (v) => widget.onSelect(v ?? false),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.bgTertiary,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: a.photoPath != null && fileExistsSync(a.photoPath!)
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: pathImage(a.photoPath!, fit: BoxFit.cover),
                    )
                  : const Icon(Icons.image_outlined, size: 18, color: AppColors.textTertiary),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    a.filename ?? a.detectionType,
                    style: AppTypography.body.copyWith(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Pothole detection',
                    style: AppTypography.caption.copyWith(color: AppColors.textTertiary, fontSize: 11),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Tooltip(
                message: a.timestamp,
                child: Text(
                  _relativeTime(a.createdAt),
                  style: AppTypography.tableData.copyWith(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
                ),
              ),
            ),
            Expanded(
              flex: 1,
              child: Text(
                '1',
                style: AppTypography.tableData.copyWith(fontWeight: FontWeight.w700, color: AppColors.accentPrimary, fontSize: 13),
              ),
            ),
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SeverityBadge(severity: a.severity, compact: true),
              ),
            ),
            Expanded(
              flex: 2,
              child: Align(
                alignment: Alignment.centerLeft,
                child: StatusBadge(status: a.status),
              ),
            ),
            SizedBox(
              width: 40,
              child: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded, size: 18, color: AppColors.textTertiary),
                color: AppColors.bgSecondary,
                onSelected: (v) {
                  if (v == 'delete') widget.onDelete();
                },
                itemBuilder: (ctx) => [
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(children: [
                      const Icon(Icons.delete_outline_rounded, size: 16, color: AppColors.error),
                      const SizedBox(width: 8),
                      Text('Delete', style: AppTypography.body.copyWith(color: AppColors.error, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
