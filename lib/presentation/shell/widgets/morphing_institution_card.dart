import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/presentation/accounts/widgets/institution_card_surface.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';

/// Morphing neon card shell rendered inside `HomeToAccountsOverlay` during flight.
final class MorphingInstitutionCard extends StatelessWidget {
  const MorphingInstitutionCard({
    super.key,
    required this.snap,
    required this.group,
    required this.radius,
    required this.targetWidth,
    required this.targetHeight,
    required this.contentOpacity,
  });

  final NoeAppSnapshot snap;
  final AccountGroupModel group;
  final double radius;
  final double targetWidth;
  final double targetHeight;
  final double contentOpacity;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final palette = tokens.brandForHex(group.colorHex);
    final childIds = snap.accounts
        .where((a) => !a.isArchived && a.accountGroupId == group.id)
        .map((a) => a.id)
        .toSet();
    final grpTxs = snap.monthTransactions
        .where(
          (tx) =>
              tx.status == TransactionStatus.confirmed &&
              tx.type == TransactionType.expense &&
              childIds.contains(tx.accountId),
        )
        .toList();
    final grpTotal = grpTxs.fold(0, (s, tx) => s + (tx.amountIdr ?? 0));
    final listenerActive = snap.sources.any(
      (s) => s.accountGroupId == group.id && s.isEnabled,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface,
          boxShadow: tokens.cardAmbientShadows(palette.glow),
        ),
        child: Opacity(
          opacity: contentOpacity,
          child: OverflowBox(
            alignment: Alignment.topLeft,
            minWidth: targetWidth,
            maxWidth: targetWidth,
            minHeight: 0,
            maxHeight: double.infinity,
            child: InstitutionCardSurface(
              group: group,
              pocketCount: childIds.length,
              totalExpenseIdr: grpTotal,
              confirmedTxCount: grpTxs.length,
              listenerActive: listenerActive,
              onOpenDetail: () {},
              onFilterTransactions: () {},
            ),
          ),
        ),
      ),
    );
  }
}
