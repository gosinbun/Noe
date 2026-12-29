import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/presentation/shared/noe_institution_logo.dart';

/// Permukaan visual Kartu Institusi Neon WCAG AAA (`#0B1218` ink, ≤ 250 baris).
final class InstitutionCardSurface extends StatelessWidget {
  const InstitutionCardSurface({
    super.key,
    required this.group,
    required this.pocketCount,
    required this.totalExpenseIdr,
    required this.confirmedTxCount,
    required this.listenerActive,
    required this.onOpenDetail,
    required this.onFilterTransactions,
  });

  final AccountGroupModel group;
  final int pocketCount;
  final int totalExpenseIdr;
  final int confirmedTxCount;
  final bool listenerActive;
  final VoidCallback onOpenDetail;
  final VoidCallback onFilterTransactions;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final ink = tokens.textOnBrightCard;
    final palette = tokens.brandForHex(group.colorHex);
    final isCash = group.groupType == AccountGroupType.cash;
    final typeLabel = switch (group.groupType) {
      AccountGroupType.bank => 'BANK',
      AccountGroupType.ewallet => 'E-WALLET',
      AccountGroupType.cash => 'MANUAL',
    };

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(NoeRadii.institutionCard),
        boxShadow: tokens.cardAmbientShadows(palette.glow),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          _decorCircle(right: -46, bottom: -66, size: 190, color: dark.cardDecorStrong),
          _decorCircle(left: -38, top: -54, size: 130, color: dark.cardDecorSoft),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _headerRow(context, typeLabel, isCash, ink),
                const SizedBox(height: 16),
                Text('Total spending this month', style: NoeTypography.caption(color: ink, weight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(CurrencyFormatter.formatIdr(totalExpenseIdr), style: NoeTypography.cardAmount(color: ink)),
                Text('$confirmedTxCount confirmed transactions', style: NoeTypography.caption(color: ink, tabular: true)),
                const SizedBox(height: 14),
                Divider(height: 1, color: dark.onBrightDivider),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      flex: 3,
                      child: _actionBtn(Icons.layers_rounded, 'Pocket Details', ink, dark.onBrightActionBg, onOpenDetail),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: _actionBtn(Icons.north_east_rounded, 'Transactions', ink, dark.onBrightActionBg, onFilterTransactions),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _decorCircle({
    double? left, double? top, double? right, double? bottom,
    required double size, required Color color,
  }) => Positioned(
    left: left, top: top, right: right, bottom: bottom,
    child: IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    ),
  );

  Widget _headerRow(BuildContext context, String typeLabel, bool isCash, Color ink) {
    final dark = context.noeTokens.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            NoeInstitutionLogoPill(
              group: group,
              width: 78,
              height: 30,
              borderRadius: NoeRadii.pill,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: dark.onBrightActionBg,
                borderRadius: BorderRadius.circular(NoeRadii.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: isCash || listenerActive ? ink : dark.onBrightMutedDot,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    isCash ? 'Manual Input' : (listenerActive ? 'Listener Active' : 'Inactive'),
                    style: NoeTypography.caption(color: ink, size: 11, weight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            Text(group.name, style: NoeTypography.cardAmount(color: ink, size: 20)),
            Text(typeLabel, style: NoeTypography.caption(color: ink, weight: FontWeight.w700)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: dark.onBrightActionBg,
                borderRadius: BorderRadius.circular(NoeRadii.pill),
              ),
              child: Text(
                '$pocketCount ${pocketCount > 1 ? 'Pockets' : 'Account'}',
                style: NoeTypography.caption(color: ink, size: 10, weight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _actionBtn(
    IconData icon, String label, Color ink, Color bg, VoidCallback onPressed,
  ) => InkWell(
    onTap: onPressed,
    borderRadius: BorderRadius.circular(NoeRadii.input),
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: NoeSpacing.minTouchTarget,
        minHeight: NoeSpacing.minTouchTarget,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(NoeRadii.input)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 16, color: ink),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: NoeTypography.caption(color: ink, size: 12, weight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
