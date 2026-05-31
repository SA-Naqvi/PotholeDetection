import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/platform_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

import '../theme/colors.dart';
import '../theme/typography.dart';
import '../theme/spacing.dart';
import '../models/anomaly.dart';
import '../store/anomalies_provider.dart';
import '../components/shared/severity_badge.dart';
import '../components/shared/empty_state.dart';
import '../components/shared/skeleton_loader.dart';
import '../components/shared/toast.dart';
import '../components/buttons/app_button.dart';

const int _pageSize = 10;

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  List<Anomaly> _rows = [];
  bool _loading = true;
  int _totalCount = 0;
  int _page = 0;
  String _search = '';
  String _severityFilter = 'all';
  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final db = ref.read(databaseServiceProvider);
    final rows = await db.getAllAnomalies(
      searchQuery: _search.isEmpty ? null : _search,
      severityFilter: _severityFilter == 'all' ? null : _severityFilter,
      limit: _pageSize,
      offset: _page * _pageSize,
    );
    final count = await db.getAnomalyCount(
      searchQuery: _search.isEmpty ? null : _search,
      severityFilter: _severityFilter == 'all' ? null : _severityFilter,
    );
    if (mounted) {
      setState(() {
        _rows = rows;
        _totalCount = count;
        _loading = false;
      });
    }
  }

  void _onSearchChanged(String val) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        _search = val;
        _page = 0;
      });
      _loadData();
    });
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _search = '';
      _severityFilter = 'all';
      _page = 0;
      _selected.clear();
    });
    _loadData();
  }

  Future<void> _deleteSelected() async {
    final ids = _selected.toList();
    final confirmed = await _showDeleteDialog(ids.length);
    if (!confirmed) return;
    await ref.read(anomaliesProvider.notifier).deleteAnomalies(ids);
    setState(() => _selected.clear());
    await _loadData();
    if (mounted) {
      AppToast.show(context, 'Deleted ${ids.length} record(s).', type: ToastType.success);
    }
  }

  Future<void> _deleteOne(String id) async {
    final confirmed = await _showDeleteDialog(1);
    if (!confirmed) return;
    await ref.read(anomaliesProvider.notifier).deleteAnomaly(id);
    await _loadData();
    if (mounted) {
      AppToast.show(context, 'Record deleted.', type: ToastType.success);
    }
  }

  Future<bool> _showDeleteDialog(int count) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Confirm Delete'),
            content: Text('Delete $count record${count == 1 ? '' : 's'}? This cannot be undone.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel')),
              TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  child: const Text('Delete')),
            ],
          ),
        ) ??
        false;
  }

  int get _totalPages => (_totalCount / _pageSize).ceil().clamp(1, 9999);

  @override
  Widget build(BuildContext context) {
    final hasFilters = _search.isNotEmpty || _severityFilter != 'all';
    final allSelected = _rows.isNotEmpty && _selected.length == _rows.length;

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text('Inference History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              _loadData();
              AppToast.show(context, 'History list refreshed.', type: ToastType.info);
            },
            tooltip: 'Refresh History',
          ),
        ],
      ),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Browse and manage past anomaly detections',
                        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      _FilterBar(
                        controller: _searchController,
                        severityFilter: _severityFilter,
                        hasFilters: hasFilters,
                        onSearch: _onSearchChanged,
                        onSeverityChanged: (v) {
                          setState(() {
                            _severityFilter = v;
                            _page = 0;
                          });
                          _loadData();
                        },
                        onClear: _clearFilters,
                      ),
                    ],
                  ),
                ),
              ),
              if (_loading)
                SliverToBoxAdapter(child: _TableSkeleton())
              else if (_rows.isEmpty)
                SliverFillRemaining(
                  child: hasFilters
                      ? EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No matches found',
                          subtitle: 'Try adjusting your search terms or filters',
                          actionLabel: 'Reset Filters',
                          onAction: _clearFilters,
                        )
                      : EmptyState(
                          icon: Icons.folder_open_rounded,
                          title: 'No inference history',
                          subtitle: 'Completed analyses will appear here',
                          actionLabel: 'Analyze Road Anomaly',
                          onAction: () => context.go('/camera'),
                        ),
                )
              else
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        _DataTable(
                          rows: _rows,
                          selected: _selected,
                          allSelected: allSelected,
                          onSelectAll: (v) {
                            setState(() {
                              if (v) {
                                _selected.addAll(_rows.map((r) => r.id));
                              } else {
                                _selected.clear();
                              }
                            });
                          },
                          onSelectRow: (id, v) {
                            setState(() {
                              if (v) {
                                _selected.add(id);
                              } else {
                                _selected.remove(id);
                              }
                            });
                          },
                          onDelete: _deleteOne,
                        ),
                        const SizedBox(height: 24),
                        _Pagination(
                          page: _page,
                          totalPages: _totalPages,
                          totalCount: _totalCount,
                          pageSize: _pageSize,
                          onPageChanged: (p) {
                            setState(() => _page = p);
                            _loadData();
                          },
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          // Bulk actions bar
          if (_selected.isNotEmpty)
            Positioned(
              bottom: 80, // Positioned beautifully above the floating tab bar
              left: 24,
              right: 24,
              child: _BulkActionsBar(
                count: _selected.length,
                onDelete: _deleteSelected,
              ),
            ),
        ],
      ),
    );
  }
}

// ── Filter Bar ─────────────────────────────────────────────────────────────

class _FilterBar extends StatelessWidget {
  final TextEditingController controller;
  final String severityFilter;
  final bool hasFilters;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onSeverityChanged;
  final VoidCallback onClear;

  const _FilterBar({
    required this.controller,
    required this.severityFilter,
    required this.hasFilters,
    required this.onSearch,
    required this.onSeverityChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          width: 260,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: TextField(
            controller: controller,
            onChanged: onSearch,
            style: AppTypography.body.copyWith(fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: 'Search by filename...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppColors.textTertiary),
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.borderSubtle),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.borderSubtle),
              ),
              fillColor: AppColors.bgSecondary,
            ),
          ),
        ),
        _SeverityDropdown(value: severityFilter, onChanged: onSeverityChanged),
        if (hasFilters)
          AppButton(
            label: 'Clear Filters',
            onPressed: onClear,
            variant: ButtonVariant.ghost,
            size: ButtonSize.small,
            leadingIcon: const Icon(Icons.clear_rounded),
          ),
      ],
    );
  }
}

class _SeverityDropdown extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _SeverityDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const options = {'all': 'All Severity', 'high': 'High', 'medium': 'Medium', 'low': 'Low'};
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: DropdownButton<String>(
        value: value,
        underline: const SizedBox(),
        dropdownColor: AppColors.bgSecondary,
        style: AppTypography.body.copyWith(fontWeight: FontWeight.w600, color: AppColors.textSecondary),
        icon: const Icon(Icons.expand_more_rounded, size: 18, color: AppColors.textTertiary),
        items: options.entries
            .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
            .toList(),
        onChanged: (v) => onChanged(v ?? 'all'),
      ),
    );
  }
}

// ── Data Table ─────────────────────────────────────────────────────────────

class _DataTable extends StatelessWidget {
  final List<Anomaly> rows;
  final Set<String> selected;
  final bool allSelected;
  final ValueChanged<bool> onSelectAll;
  final void Function(String, bool) onSelectRow;
  final ValueChanged<String> onDelete;

  const _DataTable({
    required this.rows,
    required this.selected,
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
            _TableHeader(allSelected: allSelected, onSelectAll: onSelectAll),
            ...rows.map((r) => _HistoryRow(
              anomaly: r,
              selected: selected.contains(r.id),
              onSelect: (v) => onSelectRow(r.id, v),
              onDelete: () => onDelete(r.id),
            )),
          ],
        ),
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  final bool allSelected;
  final ValueChanged<bool> onSelectAll;

  const _TableHeader({required this.allSelected, required this.onSelectAll});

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
              Expanded(flex: 3, child: _Head('Record')),
              Expanded(flex: 2, child: _Head('Date')),
              Expanded(flex: 1, child: _Head('Qty')),
              Expanded(flex: 2, child: _Head('Severity')),
              Expanded(flex: 2, child: _Head('Status')),
              const SizedBox(width: 40),
            ],
          ),
        );
      },
    );
  }
}

class _Head extends StatelessWidget {
  final String text;
  const _Head(this.text);

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: AppTypography.caption.copyWith(fontWeight: FontWeight.w700));
}

class _HistoryRow extends StatefulWidget {
  final Anomaly anomaly;
  final bool selected;
  final ValueChanged<bool> onSelect;
  final VoidCallback onDelete;

  const _HistoryRow({
    required this.anomaly,
    required this.selected,
    required this.onSelect,
    required this.onDelete,
  });

  @override
  State<_HistoryRow> createState() => _HistoryRowState();
}

class _HistoryRowState extends State<_HistoryRow> {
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

// ── Pagination ─────────────────────────────────────────────────────────────

class _Pagination extends StatelessWidget {
  final int page;
  final int totalPages;
  final int totalCount;
  final int pageSize;
  final ValueChanged<int> onPageChanged;

  const _Pagination({
    required this.page,
    required this.totalPages,
    required this.totalCount,
    required this.pageSize,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final from = page * pageSize + 1;
    final to = ((page + 1) * pageSize).clamp(0, totalCount);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PageButton(
              icon: Icons.chevron_left_rounded,
              enabled: page > 0,
              onTap: () => onPageChanged(page - 1),
            ),
            ...List.generate(totalPages.clamp(0, 7), (i) {
              return _PageButton(
                label: '${i + 1}',
                active: i == page,
                onTap: () => onPageChanged(i),
              );
            }),
            _PageButton(
              icon: Icons.chevron_right_rounded,
              enabled: page < totalPages - 1,
              onTap: () => onPageChanged(page + 1),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Showing $from–$to of $totalCount results',
          style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _PageButton extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final bool active;
  final bool enabled;
  final VoidCallback onTap;

  const _PageButton({
    this.label,
    this.icon,
    this.active = false,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: AppSpacing.transitionDefault,
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: active ? AppColors.accentPrimary : AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: active ? AppColors.accentPrimary : AppColors.borderSubtle,
            ),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AppColors.accentPrimary.withValues(alpha: 0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    )
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: icon != null
              ? Icon(icon,
                  size: 20,
                  color: enabled ? AppColors.textSecondary : AppColors.textTertiary)
              : Text(
                  label!,
                  style: AppTypography.button.copyWith(
                    color: active ? AppColors.textInverse : AppColors.textSecondary,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}

// ── Bulk Actions ───────────────────────────────────────────────────────────

class _BulkActionsBar extends StatelessWidget {
  final int count;
  final VoidCallback onDelete;

  const _BulkActionsBar({required this.count, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppColors.shadowElevated,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accentSubtle,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: AppColors.accentPrimary.withValues(alpha: 0.12)),
            ),
            child: Text(
              '$count selected',
              style: AppTypography.caption.copyWith(color: AppColors.accentPrimary, fontWeight: FontWeight.w700),
            ),
          ),
          const Spacer(),
          AppButton(
            label: 'Delete Selected',
            onPressed: onDelete,
            variant: ButtonVariant.danger,
            size: ButtonSize.small,
            leadingIcon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    );
  }
}

// ── Skeleton ───────────────────────────────────────────────────────────────

class _TableSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Column(
          children: List.generate(6, (i) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                SkeletonLoader(width: 24, height: 24, borderRadius: 4),
                const SizedBox(width: 12),
                Expanded(child: SkeletonLoader(width: double.infinity, height: 16, borderRadius: 4)),
                const SizedBox(width: 12),
                SkeletonLoader(width: 60, height: 16, borderRadius: 4),
                const SizedBox(width: 12),
                SkeletonLoader(width: 50, height: 22, borderRadius: 100),
              ],
            ),
          )),
        ),
      ),
    );
  }
}
