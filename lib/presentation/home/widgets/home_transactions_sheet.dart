import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/presentation/home/widgets/home_filter_toggle_button.dart';
import 'package:noe/presentation/home/widgets/home_sheet_controls.dart';
import 'package:noe/presentation/home/widgets/transaction_row_tile.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_cascade_reveal.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';

/// Bright White Rounded Sheet on Home: animated Filter toggle, inline Search bar, & ledger list.
final class HomeTransactionsSheet extends StatefulWidget {
  const HomeTransactionsSheet({
    super.key,
    required this.snapshot,
    required this.gutter,
    required this.minHeight,
    required this.onSelectFilter,
    required this.onSearchChanged,
    required this.onClearAccountFilter,
    required this.onTapTransaction,
    required this.onAddManual,
    this.revealTick = 0,
  });

  final NoeAppSnapshot snapshot;
  final double gutter;
  final double minHeight;
  final ValueChanged<HomeTxFilter> onSelectFilter;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearAccountFilter;
  final ValueChanged<TransactionModel> onTapTransaction;
  final VoidCallback onAddManual;
  final int revealTick;

  @override
  State<HomeTransactionsSheet> createState() => _HomeTransactionsSheetState();
}

class _HomeTransactionsSheetState extends State<HomeTransactionsSheet> {
  bool _showFilters = false;
  late final TextEditingController _searchCtrl = TextEditingController(
    text: widget.snapshot.searchQuery,
  );

  @override
  void didUpdateWidget(covariant HomeTransactionsSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.snapshot.txFilter != oldWidget.snapshot.txFilter &&
        widget.snapshot.txFilter != HomeTxFilter.all) {
      _showFilters = true;
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final light = tokens.lightSheet;
    final bottomSpacer =
        NoeSpacing.bottomNavSafeSpacer + MediaQuery.viewPaddingOf(context).bottom;
    final filtered = widget.snapshot.filteredHomeTransactions;
    final grouped = _groupByDate(filtered);
    final filterDur = NoeMotion.effective(context, NoeMotion.filterReveal);
    final hasActiveFilter = widget.snapshot.txFilter != HomeTxFilter.all;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: widget.minHeight),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: light.bgSurface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(NoeRadii.sheetTop),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: tokens.dark.sheetTopShadow,
              blurRadius: 24,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        padding: EdgeInsets.fromLTRB(widget.gutter, 16, widget.gutter, bottomSpacer),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            NoeCascadeReveal(
              index: 4,
              revealTick: widget.revealTick,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'Transactions',
                        style: NoeTypography.sectionTitle(color: light.textPrimary),
                      ),
                      HomeFilterToggleButton(
                        isOpen: _showFilters,
                        hasActiveFilter: hasActiveFilter,
                        duration: filterDur,
                        onTap: () => setState(() => _showFilters = !_showFilters),
                      ),
                    ],
                  ),
                  HomeSheetControls(
                    snapshot: widget.snapshot,
                    showFilters: _showFilters,
                    searchController: _searchCtrl,
                    onSearchChanged: widget.onSearchChanged,
                    onSelectFilter: widget.onSelectFilter,
                    onClearAccountFilter: widget.onClearAccountFilter,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            if (filtered.isEmpty)
              NoeCascadeReveal(
                index: 5,
                revealTick: widget.revealTick,
                child: NoeEmptyStateCard(
                  icon: Icons.receipt_long_rounded,
                  title: 'No transactions this month',
                  subtitle: 'Try adjusting your filter or record a cash transaction manually.',
                  ctaLabel: '+ Add Manual Transaction',
                  onCta: widget.onAddManual,
                  isLightSurface: true,
                ),
              )
            else
              ...grouped.entries.toList().asMap().entries.map((indexed) {
                final groupIdx = indexed.key;
                final entry = indexed.value;
                return NoeCascadeReveal(
                  index: 5 + groupIdx,
                  revealTick: widget.revealTick,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          CurrencyFormatter.formatDateHeading(entry.key).toUpperCase(),
                          style: NoeTypography.caption(
                            color: light.textMuted,
                            size: 11,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...entry.value.map(
                          (tx) => TransactionRowTile(
                            transaction: tx,
                            snapshot: widget.snapshot,
                            onTap: () => widget.onTapTransaction(tx),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            const NoeKeyboardSpacer(),
          ],
        ),
      ),
    );
  }

  Map<DateTime, List<TransactionModel>> _groupByDate(
    List<TransactionModel> items,
  ) {
    final map = <DateTime, List<TransactionModel>>{};
    for (final tx in items) {
      final key = DateTime(tx.occurredAt.year, tx.occurredAt.month, tx.occurredAt.day);
      map.putIfAbsent(key, () => <TransactionModel>[]).add(tx);
    }
    return map;
  }
}
