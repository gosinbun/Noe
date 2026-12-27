import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/core/utils/icon_registry.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';

/// Uniform 2-line monochrome transaction row with flush right-aligned tabular nominals.
final class TransactionRowTile extends StatelessWidget {
  const TransactionRowTile({
    super.key,
    required this.transaction,
    required this.snapshot,
    required this.onTap,
  });

  final TransactionModel transaction;
  final NoeAppSnapshot snapshot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final light = tokens.lightSheet;
    final srcAcc = snapshot.accountById(transaction.accountId);
    final srcGrp = srcAcc != null ? snapshot.groupById(srcAcc.accountGroupId) : null;
    final destAcc = transaction.destinationAccountId != null
        ? snapshot.accountById(transaction.destinationAccountId ?? '')
        : null;
    final cat = snapshot.categoryById(transaction.categoryId);
    final timeStr = CurrencyFormatter.formatTime(transaction.occurredAt);
    final isTransfer = transaction.type == TransactionType.transfer;
    final isPending = transaction.status == TransactionStatus.pendingConfirmation;
    final dotColor = tokens.brandForHex(srcGrp?.colorHex ?? '#E2E8F0').surface;

    final subLine = isTransfer && destAcc != null
        ? '${srcAcc?.name ?? 'Account'} → ${destAcc.name} • $timeStr'
        : '${srcAcc?.name ?? 'Account'} • ${cat?.name ?? 'Other'} • $timeStr';
    final iconKey = isTransfer ? 'arrow-left-right' : (cat?.iconKey ?? 'tag');
    final amountColor = isTransfer
        ? tokens.semantic.amountTransferLight
        : tokens.semantic.amountExpenseLight;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 62),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 9),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 44,
                height: 44,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isTransfer
                            ? light.bgTransferIcon
                            : light.bgSubtle,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        NoeIconRegistry.byKey(iconKey),
                        size: 20,
                        color: light.textPrimary,
                      ),
                    ),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: light.bgSurface,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      transaction.merchantName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NoeTypography.listTitle(color: light.textPrimary),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NoeTypography.caption(
                        color: light.textSecondary,
                        size: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    CurrencyFormatter.formatTransactionAmount(transaction),
                    maxLines: 1,
                    textAlign: TextAlign.right,
                    style: NoeTypography.listAmount(
                      color: amountColor,
                      size: 14,
                    ),
                  ),
                  if (isPending) ...<Widget>[
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: transaction.isForeignCurrency
                                ? tokens.semantic.statusInfoText
                                : tokens.semantic.statusPendingText,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          transaction.isForeignCurrency ? 'FX' : 'Review',
                          style: NoeTypography.caption(
                            color: transaction.isForeignCurrency
                                ? tokens.semantic.statusInfoText
                                : tokens.semantic.statusPendingText,
                            size: 10,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
