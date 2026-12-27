import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Transaction summary card inside `LargeAmountConfirmDialog`.
final class ConfirmDialogSummaryCard extends StatelessWidget {
  const ConfirmDialogSummaryCard({
    super.key,
    required this.transaction,
    required this.accountName,
    this.fxLabel,
  });

  final TransactionModel transaction;
  final String accountName;
  final String? fxLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final displayAmount = transaction.amountIdr != null
        ? CurrencyFormatter.formatIdr(transaction.amountIdr ?? 0)
        : (fxLabel ?? 'IDR rate needed');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark.bgInsetCard,
        borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
        border: Border.all(color: dark.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Text(
                  accountName,
                  overflow: TextOverflow.ellipsis,
                  style: NoeTypography.caption(color: dark.textSecondary, size: 12),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${CurrencyFormatter.formatShortDate(transaction.occurredAt)} • ${CurrencyFormatter.formatTime(transaction.occurredAt)}',
                style: NoeTypography.caption(color: dark.textMuted, tabular: true),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (fxLabel != null) ...<Widget>[
            NoeStatusBadge(label: 'FX $fxLabel', tone: NoeBadgeTone.info),
            const SizedBox(height: 6),
          ],
          Text(
            transaction.merchantName,
            style: NoeTypography.sectionTitle(color: dark.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            displayAmount,
            style: NoeTypography.cardAmount(
              color: tokens.semantic.confirmHighlight,
            ),
          ),
          if (transaction.note.isNotEmpty) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              transaction.note,
              style: NoeTypography.caption(color: dark.textSecondary, size: 12),
            ),
          ],
        ],
      ),
    );
  }
}
