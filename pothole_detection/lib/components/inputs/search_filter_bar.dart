import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../theme/typography.dart';
import '../../theme/spacing.dart';
import '../buttons/app_button.dart';

class SearchFilterBar extends StatelessWidget {
  final TextEditingController searchController;
  final String severityFilter;
  final bool hasActiveFilters;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSeverityChanged;
  final VoidCallback onClearFilters;

  const SearchFilterBar({
    super.key,
    required this.searchController,
    required this.severityFilter,
    required this.hasActiveFilters,
    required this.onSearchChanged,
    required this.onSeverityChanged,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: 260,
          height: AppSpacing.inputHeight,
          child: TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            style: AppTypography.body,
            decoration: InputDecoration(
              hintText: 'Search by filename...',
              prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.textTertiary),
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
            ),
          ),
        ),
        _SeverityDropdown(
          value: severityFilter,
          onChanged: onSeverityChanged,
        ),
        if (hasActiveFilters)
          AppButton(
            label: 'Clear',
            onPressed: onClearFilters,
            variant: ButtonVariant.ghost,
            size: ButtonSize.small,
            leadingIcon: const Icon(Icons.clear),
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
    const options = {
      'all': 'All Severity',
      'high': 'High',
      'medium': 'Medium',
      'low': 'Low',
    };
    return Container(
      height: AppSpacing.inputHeight,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.bgInput,
        borderRadius: BorderRadius.circular(AppSpacing.borderRadiusDefault),
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: DropdownButton<String>(
        value: value,
        underline: const SizedBox(),
        dropdownColor: AppColors.bgSecondary,
        style: AppTypography.body,
        icon: const Icon(Icons.expand_more, size: 18, color: AppColors.textTertiary),
        items: options.entries
            .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
            .toList(),
        onChanged: (v) => onChanged(v ?? 'all'),
      ),
    );
  }
}
