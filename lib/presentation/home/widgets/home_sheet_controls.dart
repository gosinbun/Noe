import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';

/// Inline Search bar, animated pill filter chips, and active account chip on Home White Sheet.
final class HomeSheetControls extends StatelessWidget {
  const HomeSheetControls({
    super.key,
    required this.snapshot,
    required this.showFilters,
    required this.searchController,
    required this.onSearchChanged,
    required this.onSelectFilter,
    required this.onClearAccountFilter,
  });

  final NoeAppSnapshot snapshot;
  final bool showFilters;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<HomeTxFilter> onSelectFilter;
  final VoidCallback onClearAccountFilter;

  @override
  Widget build(BuildContext context) {
    final duration = NoeMotion.effective(context, NoeMotion.filterReveal);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _buildSearchArea(context),
        AnimatedSize(
          duration: duration,
          curve: NoeMotion.morphCurve,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: duration,
            switchInCurve: NoeMotion.morphCurve,
            switchOutCurve: NoeMotion.navCurve,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, -0.22),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: showFilters
                ? _buildFilterChips(context, duration)
                : const SizedBox.shrink(key: ValueKey<String>('filters_hidden')),
          ),
        ),
        if (snapshot.accountFilterId != null) _buildAccountChip(context),
      ],
    );
  }

  Widget _buildSearchArea(BuildContext context) {
    final light = context.noeTokens.lightSheet;
    final hasQuery = snapshot.searchQuery.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 4),
      child: TextField(
        controller: searchController,
        scrollPadding: const EdgeInsets.only(bottom: 120),
        style: NoeTypography.body(color: light.textPrimary, size: 14),
        decoration: InputDecoration(
          hintText: 'Search merchant, pocket, category...',
          hintStyle: NoeTypography.body(color: light.textMuted, size: 13),
          prefixIcon: Icon(Icons.search_rounded, color: light.textMuted, size: 20),
          suffixIcon: hasQuery
              ? IconButton(
                  tooltip: 'Clear search',
                  icon: Icon(Icons.close_rounded, color: light.textMuted, size: 18),
                  onPressed: () {
                    searchController.clear();
                    onSearchChanged('');
                  },
                )
              : null,
          filled: true,
          fillColor: light.bgSubtle,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(NoeRadii.pill),
            borderSide: BorderSide(color: light.borderSubtle),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(NoeRadii.pill),
            borderSide: BorderSide(color: light.borderSubtle),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(NoeRadii.pill),
            borderSide: BorderSide(color: light.textPrimary),
          ),
        ),
        onChanged: onSearchChanged,
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, Duration duration) {
    final light = context.noeTokens.lightSheet;
    const items = <(HomeTxFilter, String)>[
      (HomeTxFilter.all, 'All'),
      (HomeTxFilter.expense, 'Expense'),
      (HomeTxFilter.transfer, 'Transfer'),
      (HomeTxFilter.income, 'Income'),
      (HomeTxFilter.pending, 'Pending'),
    ];

    return SingleChildScrollView(
      key: const ValueKey<String>('filters_shown'),
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: items.map((entry) {
          final active = snapshot.txFilter == entry.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              onTap: () => onSelectFilter(entry.$1),
              borderRadius: BorderRadius.circular(NoeRadii.pill),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: NoeSpacing.minTouchTarget,
                  minHeight: NoeSpacing.minTouchTarget,
                ),
                child: Center(
                  child: AnimatedContainer(
                    duration: duration,
                    curve: NoeMotion.morphCurve,
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                    decoration: BoxDecoration(
                      color: active ? light.textPrimary : light.bgSubtle,
                      borderRadius: BorderRadius.circular(NoeRadii.pill),
                    ),
                    child: Text(
                      entry.$2,
                      style: NoeTypography.caption(
                        color: active ? light.bgSurface : light.textSecondary,
                        size: 12,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAccountChip(BuildContext context) {
    final light = context.noeTokens.lightSheet;
    final fid = snapshot.accountFilterId ?? '';
    final label = snapshot.groupById(fid)?.name ??
        snapshot.accountById(fid)?.name ??
        'Account';
    return Container(
      margin: const EdgeInsets.only(top: 4, bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: light.bgSubtle,
        borderRadius: BorderRadius.circular(NoeRadii.pill),
        border: Border.all(color: light.borderSubtle),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Expanded(
            child: Text(
              'Account filter: $label',
              style: NoeTypography.caption(
                color: light.textPrimary,
                size: 12,
                weight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: onClearAccountFilter,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, NoeSpacing.minTouchTarget),
              foregroundColor: light.textSecondary,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
