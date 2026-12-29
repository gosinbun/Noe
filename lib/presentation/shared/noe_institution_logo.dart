import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/domain/entities/account_models.dart';

/// Maps institution group IDs to bundled offline-first official logo PNGs.
final class NoeInstitutionLogoAssets {
  const NoeInstitutionLogoAssets._();

  static String? assetPathFor(String groupId, {String? groupName}) {
    final byId = switch (groupId) {
      'grp_jago' => 'assets/institutions/grp_jago.png',
      'grp_gopay' => 'assets/institutions/grp_gopay.png',
      'grp_bca' => 'assets/institutions/grp_bca.png',
      'grp_ovo' => 'assets/institutions/grp_ovo.png',
      'grp_shopee' => 'assets/institutions/grp_shopee.png',
      'grp_mandiri' => 'assets/institutions/grp_mandiri.png',
      'grp_bri' => 'assets/institutions/grp_bri.png',
      'grp_bni' => 'assets/institutions/grp_bni.png',
      'grp_seabank' => 'assets/institutions/grp_seabank.png',
      'grp_dana' => 'assets/institutions/grp_dana.png',
      _ => null,
    };
    if (byId != null) return byId;
    final lower = (groupName ?? '').toLowerCase();
    if (lower.contains('jago')) return 'assets/institutions/grp_jago.png';
    if (lower.contains('gopay')) return 'assets/institutions/grp_gopay.png';
    if (lower.contains('bca')) return 'assets/institutions/grp_bca.png';
    if (lower.contains('ovo')) return 'assets/institutions/grp_ovo.png';
    if (lower.contains('shopee')) return 'assets/institutions/grp_shopee.png';
    if (lower.contains('mandiri')) return 'assets/institutions/grp_mandiri.png';
    if (lower.contains('bri')) return 'assets/institutions/grp_bri.png';
    if (lower.contains('bni')) return 'assets/institutions/grp_bni.png';
    if (lower.contains('seabank')) return 'assets/institutions/grp_seabank.png';
    if (lower.contains('dana')) return 'assets/institutions/grp_dana.png';
    return null;
  }
}

/// Crisp white rounded pill badge displaying an institution's official logo.
final class NoeInstitutionLogoPill extends StatelessWidget {
  const NoeInstitutionLogoPill({
    super.key,
    required this.group,
    required this.width,
    required this.height,
    this.borderRadius = NoeRadii.pill,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    this.vertical = false,
  });

  final AccountGroupModel group;
  final double width;
  final double height;
  final double borderRadius;
  final EdgeInsets padding;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final assetPath = NoeInstitutionLogoAssets.assetPathFor(
      group.id,
      groupName: group.name,
    );

    final Widget mark = assetPath != null
        ? Image.asset(
            assetPath,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            semanticLabel: '${group.name} logo',
          )
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.payments_rounded,
                  size: vertical ? 11 : 14,
                  color: tokens.textOnBrightCard,
                ),
                const SizedBox(width: 3),
                Text(
                  group.name,
                  style: NoeTypography.caption(
                    color: tokens.textOnBrightCard,
                    size: vertical ? 9 : 11,
                    weight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          );

    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: tokens.lightSheet.bgSurface,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: tokens.dark.onBrightDivider,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: vertical ? RotatedBox(quarterTurns: 1, child: mark) : mark,
    );
  }
}

/// Miniature bank card face shared by `EdgePeekingCardStack` and `MorphingInstitutionCard`
/// so the Home <-> Accounts shared-element flight hands off with zero visual pop.
final class HomeMiniCardFace extends StatelessWidget {
  const HomeMiniCardFace({
    super.key,
    required this.group,
    required this.cardIndex,
  });

  final AccountGroupModel group;
  final int cardIndex;

  @override
  Widget build(BuildContext context) {
    final dark = context.noeTokens.dark;
    if (cardIndex == 0) {
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: 12,
            left: 7,
            right: 7,
            child: Center(
              child: NoeInstitutionLogoPill(
                group: group,
                width: 54,
                height: 24,
                borderRadius: 10,
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
              ),
            ),
          ),
          Positioned(
            left: 10,
            bottom: 12,
            child: Container(
              width: 16,
              height: 11,
              decoration: BoxDecoration(
                color: dark.onBrightActionBg,
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: dark.onBrightDivider, width: 1),
              ),
            ),
          ),
        ],
      );
    }

    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(right: 2),
        child: NoeInstitutionLogoPill(
          group: group,
          width: 13,
          height: 48,
          borderRadius: NoeRadii.pill,
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 5),
          vertical: true,
        ),
      ),
    );
  }
}
