import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

export 'package:noe/presentation/modals/transaction_account_fields.dart';

/// Top banners (failed notification / FX), sliding pill segmented bar, & footer for `TransactionFormSheet`.
final class TransactionFormTopBanners extends StatelessWidget {
  const TransactionFormTopBanners({
    super.key,
    this.failedItem,
    this.editTransaction,
  });

  final StagingNotificationModel? failedItem;
  final TransactionModel? editTransaction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final fail = failedItem;
    final edit = editTransaction;

    return Column(
      children: <Widget>[
        if (fail != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: tokens.dark.bgCodeBlock,
              borderRadius: BorderRadius.circular(NoeRadii.input),
              border: Border.all(color: tokens.semantic.errorBorderDark),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Failed Notification Preview (Masked) • ${fail.appLabel}',
                  style: NoeTypography.caption(
                    color: tokens.semantic.errorTextDark,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${fail.titleMasked} — ${fail.bodyMasked}',
                  style: NoeTypography.mono(color: tokens.dark.textBodySoft),
                ),
              ],
            ),
          ),
        if (edit != null && edit.isForeignCurrency)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: tokens.semantic.statusInfoBg,
              borderRadius: BorderRadius.circular(NoeRadii.input),
            ),
            child: Text(
              'Original FX: ${edit.originalAmountMinor != null ? CurrencyFormatter.formatForeignAmount(edit.currencyCode, edit.originalAmountMinor ?? 0) : edit.currencyCode} — enter the final IDR amount below.',
              style: NoeTypography.caption(
                color: tokens.semantic.statusInfoText,
                size: 12,
                weight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

final class TransactionTypeSegmentedBar extends StatelessWidget {
  const TransactionTypeSegmentedBar({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final TransactionType selected;
  final ValueChanged<TransactionType> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    const items = <(TransactionType, String)>[
      (TransactionType.expense, 'Expense'),
      (TransactionType.transfer, 'Transfer'),
      (TransactionType.income, 'Income'),
    ];
    final activeIdx = items.indexWhere((e) => e.$1 == selected).clamp(0, 2);
    final slideDur = NoeMotion.effective(context, NoeMotion.navSlideFocus);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: tokens.dark.bgCanvas,
        borderRadius: BorderRadius.circular(NoeRadii.pill),
        border: Border.all(color: tokens.dark.borderSubtle),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slotW = constraints.maxWidth / items.length;
          return SizedBox(
            height: NoeSpacing.minTouchTarget,
            child: Stack(
              children: <Widget>[
                AnimatedPositioned(
                  duration: slideDur,
                  curve: NoeMotion.morphCurve,
                  left: activeIdx * slotW,
                  top: 0,
                  width: slotW,
                  height: NoeSpacing.minTouchTarget,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.lightSheet.bgSurface,
                      borderRadius: BorderRadius.circular(NoeRadii.pill),
                    ),
                  ),
                ),
                Row(
                  children: items.map((entry) {
                    final active = selected == entry.$1;
                    return Expanded(
                      child: InkWell(
                        onTap: () => onSelect(entry.$1),
                        borderRadius: BorderRadius.circular(NoeRadii.pill),
                        child: Center(
                          child: Text(
                            entry.$2,
                            style: NoeTypography.caption(
                              color: active
                                  ? tokens.lightSheet.textPrimary
                                  : tokens.dark.textSecondary,
                              size: 12,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

final class TransactionFormFooter extends StatelessWidget {
  const TransactionFormFooter({
    super.key,
    required this.isEdit,
    required this.submitting,
    required this.onDelete,
    required this.onSubmit,
  });

  final bool isEdit;
  final bool submitting;
  final VoidCallback onDelete;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    return Row(
      children: <Widget>[
        if (isEdit) ...<Widget>[
          NoePillButton(
            label: 'Delete',
            backgroundColor: tokens.semantic.errorSurfaceDark,
            foregroundColor: tokens.semantic.errorTextDark,
            borderColor: tokens.semantic.errorBorderDark,
            onPressed: submitting ? null : onDelete,
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: NoePillButton(
            label: submitting ? 'Saving...' : 'Save Transaction',
            expanded: true,
            backgroundColor: tokens.lightSheet.bgSurface,
            foregroundColor: tokens.lightSheet.textPrimary,
            onPressed: submitting ? null : onSubmit,
          ),
        ),
      ],
    );
  }
}
