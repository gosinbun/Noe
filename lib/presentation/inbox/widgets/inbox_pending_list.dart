import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Daftar antrean Perlu Konfirmasi (nominal besar `expense` & valas offline) di Inbox.
final class InboxPendingList extends StatelessWidget {
  const InboxPendingList({
    super.key,
    required this.snapshot,
    required this.onQuickConfirm,
    required this.onOpenOptions,
  });

  final NoeAppSnapshot snapshot;
  final ValueChanged<TransactionModel> onQuickConfirm;
  final ValueChanged<TransactionModel> onOpenOptions;

  @override
  Widget build(BuildContext context) {
    if (snapshot.pendingConfirmations.isEmpty) {
      return const NoeEmptyStateCard(
        icon: Icons.check_circle_outline_rounded,
        title: 'All large transactions confirmed',
        subtitle: 'No pending items waiting in the queue.',
      );
    }
    final tokens = context.noeTokens;
    final dark = tokens.dark;

    return Column(
      children: snapshot.pendingConfirmations.map((tx) {
        final acc = snapshot.accountById(tx.accountId)?.name ?? 'Account';
        final fxBadge = tx.isForeignCurrency && tx.originalAmountMinor != null
            ? 'FX ${CurrencyFormatter.formatForeignAmount(tx.currencyCode, tx.originalAmountMinor ?? 0)}'
            : 'Large Amount';

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: dark.bgElevated,
            borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
            border: Border.all(color: dark.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        NoeStatusBadge(
                          label: fxBadge,
                          tone: tx.isForeignCurrency
                              ? NoeBadgeTone.info
                              : NoeBadgeTone.pending,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          tx.merchantName,
                          style: NoeTypography.listTitle(color: dark.textPrimary),
                        ),
                        Text(
                          '$acc • ${CurrencyFormatter.formatShortDate(tx.occurredAt)} ${CurrencyFormatter.formatTime(tx.occurredAt)}',
                          style: NoeTypography.caption(color: dark.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    CurrencyFormatter.formatTransactionAmount(tx),
                    style: NoeTypography.listAmount(
                      color: dark.textPrimary,
                      size: 15,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: NoePillButton(
                      label: tx.amountIdr == null
                          ? 'Enter Rate & Confirm'
                          : 'Confirm',
                      expanded: true,
                      backgroundColor: tokens.lightSheet.bgSurface,
                      foregroundColor: tokens.lightSheet.textPrimary,
                      onPressed: () => onQuickConfirm(tx),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: NoePillButton(
                      label: 'More Options / Edit',
                      expanded: true,
                      backgroundColor: dark.bgCardSubtle,
                      foregroundColor: dark.textPrimary,
                      onPressed: () => onOpenOptions(tx),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
