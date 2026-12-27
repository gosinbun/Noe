import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Sheet rincian institusi & sub-akun/Kantong lengkap dengan progress bar (`DESIGN.md` §4.3).
final class AccountDetailSheet extends StatelessWidget {
  const AccountDetailSheet({
    super.key,
    required this.group,
    required this.snapshot,
    required this.onAddPocket,
    required this.onEditPocket,
    required this.onFilterPocket,
  });

  final AccountGroupModel group;
  final NoeAppSnapshot snapshot;
  final VoidCallback onAddPocket;
  final ValueChanged<AccountModel> onEditPocket;
  final ValueChanged<String> onFilterPocket;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final palette = tokens.brandForHex(group.colorHex);
    final pockets = snapshot.accounts
        .where((a) => !a.isArchived && a.accountGroupId == group.id)
        .toList();
    final confirmedExpenses = snapshot.monthTransactions
        .where(
          (t) =>
              t.status == TransactionStatus.confirmed &&
              t.type == TransactionType.expense,
        )
        .toList();
    final totalGroup = confirmedExpenses
        .where((t) => pockets.any((p) => p.id == t.accountId))
        .fold(0, (s, t) => s + (t.amountIdr ?? 0));

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        group.name,
                        style: NoeTypography.sectionTitle(color: dark.textPrimary),
                      ),
                      Text(
                        'Combined total: ${CurrencyFormatter.formatIdr(totalGroup)}',
                        style: NoeTypography.caption(
                          color: dark.textSecondary,
                          tabular: true,
                        ),
                      ),
                    ],
                  ),
                ),
                NoeIconButton(
                  icon: Icons.close_rounded,
                  tooltip: 'Close institution details',
                  backgroundColor: dark.transparent,
                  borderColor: dark.transparent,
                  iconColor: dark.textSecondary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'INSTITUTION SUMMARY • ${CurrencyFormatter.formatMonthYear(snapshot.selectedMonth).toUpperCase()}',
                    style: NoeTypography.caption(
                      color: tokens.textOnBrightCard,
                      size: 10,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.formatIdr(totalGroup),
                    style: NoeTypography.cardAmount(
                      color: tokens.textOnBrightCard,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${pockets.length} active pocket(s) / sub-account(s)',
                    style: NoeTypography.caption(
                      color: tokens.textOnBrightCard,
                      size: 12,
                      weight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text(
                  'POCKET BREAKDOWN',
                  style: NoeTypography.caption(
                    color: dark.textSecondary,
                    size: 11,
                    weight: FontWeight.w700,
                  ),
                ),
                TextButton.icon(
                  onPressed: onAddPocket,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, NoeSpacing.minTouchTarget),
                    foregroundColor: tokens.semantic.netPositiveDark,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Add Pocket'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...pockets.map((pocket) {
              final pTx =
                  confirmedExpenses.where((t) => t.accountId == pocket.id).toList();
              final pSum = pTx.fold(0, (s, t) => s + (t.amountIdr ?? 0));
              final pct = totalGroup > 0 ? ((pSum / totalGroup) * 100).round() : 0;

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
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
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                pocket.name,
                                style: NoeTypography.listTitle(
                                  color: dark.textPrimary,
                                ),
                              ),
                              Text(
                                'Aliases: ${pocket.subAccountAliases.isEmpty ? '-' : pocket.subAccountAliases.join(', ')}',
                                style: NoeTypography.caption(
                                  color: dark.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            Text(
                              CurrencyFormatter.formatIdr(pSum),
                              style: NoeTypography.listAmount(
                                color: dark.textPrimary,
                              ),
                            ),
                            Text(
                              '${pTx.length} tx • $pct%',
                              style: NoeTypography.caption(
                                color: dark.textSecondary,
                                tabular: true,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(NoeRadii.pill),
                      child: LinearProgressIndicator(
                        value: (pct / 100).clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: dark.borderSubtle,
                        valueColor: AlwaysStoppedAnimation<Color>(palette.surface),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        TextButton(
                          onPressed: () => onFilterPocket(pocket.id),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, NoeSpacing.minTouchTarget),
                            foregroundColor: tokens.brandForHex('#38B6FF').surface,
                            padding: EdgeInsets.zero,
                          ),
                          child: const Text('View transactions →'),
                        ),
                        NoeIconButton(
                          icon: Icons.edit_rounded,
                          tooltip: 'Edit ${pocket.name}',
                          backgroundColor: dark.bgCardSubtle,
                          iconColor: dark.textPrimary,
                          onPressed: () => onEditPocket(pocket),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
