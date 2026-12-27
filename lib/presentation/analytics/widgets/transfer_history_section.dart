import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Seksi khusus Riwayat Perpindahan Uang terpisah dari Pengeluaran (`DESIGN.md` §5.1).
final class TransferHistorySection extends StatelessWidget {
  const TransferHistorySection({
    super.key,
    required this.transfers,
    required this.snapshot,
    required this.onEditTransfer,
    required this.onDeleteTransfer,
  });

  final List<TransactionModel> transfers;
  final NoeAppSnapshot snapshot;
  final ValueChanged<TransactionModel> onEditTransfer;
  final ValueChanged<TransactionModel> onDeleteTransfer;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Transfer History',
                    style: NoeTypography.listTitle(color: dark.textPrimary),
                  ),
                  Text(
                    'Tracked separately • Excluded from total spending',
                    style: NoeTypography.caption(color: dark.textSecondary),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: dark.bgCardSubtle,
                borderRadius: BorderRadius.circular(NoeRadii.pill),
              ),
              child: Text(
                '${transfers.length} items',
                style: NoeTypography.caption(
                  color: dark.textPrimary,
                  weight: FontWeight.w700,
                  tabular: true,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (transfers.isEmpty)
          const NoeEmptyStateCard(
            icon: Icons.swap_horiz_rounded,
            title: 'No transfers in this period',
            subtitle: 'E-wallet top-ups and own-account transfers appear here.',
          )
        else
          ...transfers.map((tx) {
            final fromName = snapshot.accountById(tx.accountId)?.name ?? 'Source Account';
            final toName = tx.destinationAccountId != null
                ? (snapshot.accountById(tx.destinationAccountId ?? '')?.name ??
                    'Own Account')
                : 'Own Account';

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: dark.bgElevated,
                borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
                border: Border.all(color: dark.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '$fromName → $toName',
                          style: NoeTypography.listTitle(
                            color: dark.textPrimary,
                            size: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '⇄ ${CurrencyFormatter.formatIdr(tx.amountIdr ?? 0)}',
                        style: NoeTypography.listAmount(
                          color: dark.textBodySoft,
                          size: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: <Widget>[
                      NoeStatusBadge(
                        label: tx.isPairedTransfer ? 'Auto-Paired' : 'Manual',
                        tone: tx.isPairedTransfer
                            ? NoeBadgeTone.active
                            : NoeBadgeTone.info,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${CurrencyFormatter.formatShortDate(tx.occurredAt)} • ${CurrencyFormatter.formatTime(tx.occurredAt)}',
                          style: NoeTypography.caption(
                            color: dark.textMuted,
                            tabular: true,
                          ),
                        ),
                      ),
                      NoeIconButton(
                        icon: Icons.edit_rounded,
                        tooltip: 'Edit transfer',
                        backgroundColor: dark.bgCardSubtle,
                        iconColor: dark.textPrimary,
                        onPressed: () => onEditTransfer(tx),
                      ),
                      const SizedBox(width: 6),
                      NoeIconButton(
                        icon: Icons.delete_outline_rounded,
                        tooltip: 'Delete transfer',
                        backgroundColor: tokens.semantic.errorSurfaceDark,
                        borderColor: tokens.semantic.errorBorderDark,
                        iconColor: tokens.semantic.errorTextDark,
                        onPressed: () => onDeleteTransfer(tx),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
