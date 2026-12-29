import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/presentation/accounts/widgets/institution_card_surface.dart';
import 'package:noe/presentation/home/widgets/edge_peeking_card_stack.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_institution_logo.dart';
import 'package:noe/presentation/shared/noe_responsive_frame.dart';

/// Pure geometry and opacity math for `HomeToAccountsOverlay`, supporting both
/// pixel-locked top starts and scrolled-down starts cleanly.
final class CardFlightCurves {
  const CardFlightCurves._();

  static ({
    double fallbackCardLeft,
    double fallbackCardW,
    double fallbackTop0,
    Rect startBase,
  }) computeBounds({
    required Size screen,
    required double safeTop,
    required int cardCount,
    required Rect? homePeekRect,
  }) {
    final frameW = screen.width < NoeSpacing.maxContentWidth
        ? screen.width
        : NoeSpacing.maxContentWidth;
    final frameLeft = (screen.width - frameW) / 2;
    final gutter = NoeResponsiveFrame.gutterForWidth(frameW);
    final cardLeft = frameLeft + gutter;
    final cardW = frameW - (gutter * 2);
    final top0 = safeTop + 16 + 48 + 18;
    final deckW = EdgePeekingCardStack.cardWidth +
        ((cardCount - 1) * EdgePeekingCardStack.cardStepX);
    final startBase = homePeekRect ??
        Rect.fromLTWH(
          cardLeft + cardW - deckW,
          safeTop + 116,
          deckW,
          EdgePeekingCardStack.deckHeight,
        );
    return (
      fallbackCardLeft: cardLeft,
      fallbackCardW: cardW,
      fallbackTop0: top0,
      startBase: startBase,
    );
  }

  static ({Rect rect, double radius, double targetWidth, double targetHeight})
  interpolateCard({
    required int index,
    required double t,
    required double p1,
    required double entryShiftX,
    required Rect startBase,
    required List<Rect?> accountRects,
    required double fallbackCardLeft,
    required double fallbackCardW,
    required double fallbackTop0,
  }) {
    const fallbackCardH = 264.0;
    const fallbackGap = 16.0;
    final targetRect = (index < accountRects.length ? accountRects[index] : null) ??
        Rect.fromLTWH(
          fallbackCardLeft,
          fallbackTop0 + (index * (fallbackCardH + fallbackGap)),
          fallbackCardW,
          fallbackCardH,
        );
    final slot0Top =
        (accountRects.isNotEmpty ? accountRects[0]?.top : null) ?? fallbackTop0;
    final insetY = index * EdgePeekingCardStack.cardStepY;
    final frame1 = Rect.fromLTWH(
      startBase.left + (index * EdgePeekingCardStack.cardStepX) + entryShiftX,
      startBase.top + insetY,
      EdgePeekingCardStack.cardWidth,
      startBase.height - (insetY * 2),
    );
    final stackW = targetRect.width * (1.0 - (index * 0.035));
    final frame2 = Rect.fromLTWH(
      targetRect.left + ((targetRect.width - stackW) / 2),
      slot0Top + (index * 28.0),
      stackW,
      targetRect.height,
    );
    final p2 = Interval(
      index == 0 ? 0.40 : (index == 1 ? 0.42 : 0.48),
      index == 0 ? 0.72 : (index == 1 ? 0.90 : 1.00),
      curve: NoeMotion.morphCurve,
    ).transform(t);
    final rect12 = Rect.lerp(frame1, frame2, p1) ?? frame2;
    return (
      rect: Rect.lerp(rect12, targetRect, p2) ?? targetRect,
      radius: lerpDouble(
            EdgePeekingCardStack.cardRadius,
            NoeRadii.institutionCard,
            p1,
          ) ??
          NoeRadii.institutionCard,
      targetWidth: targetRect.width,
      targetHeight: targetRect.height,
    );
  }

  static double veilOpacity({
    required double t,
    required bool reverse,
    required bool startFromScrolled,
  }) {
    if (!startFromScrolled) {
      return t <= 0.38
          ? const Interval(0.0, 0.38, curve: Curves.easeInOut).transform(t)
          : 1.0 - const Interval(0.40, 0.62, curve: Curves.easeOut).transform(t);
    }
    if (!reverse) {
      return t <= 0.26
          ? const Interval(0.0, 0.26, curve: Curves.easeOut).transform(t)
          : (t <= 0.40
              ? 1.0
              : 1.0 - const Interval(0.40, 0.62, curve: Curves.easeOut).transform(t));
    }
    // Reverse from scrolled Accounts: quickly lift dark veil over old scrolled list,
    // hold solid through branch switch at 0.38, then reveal Home Hero smoothly.
    if (t >= 0.80) {
      return 1.0 - const Interval(0.80, 1.0, curve: Curves.easeOut).transform(t);
    }
    if (t >= 0.38) return 1.0;
    return const Interval(0.0, 0.38, curve: Curves.easeInOut).transform(t);
  }

  static double deckOpacity({
    required double t,
    required bool reverse,
    required bool startFromScrolled,
  }) {
    if (!startFromScrolled) return 1.0;
    if (!reverse) {
      return const Interval(0.0, 0.18, curve: Curves.easeOut).transform(t);
    }
    return 1.0 - const Interval(0.84, 1.0, curve: Curves.easeIn).transform(t);
  }

  static double scrolledEntryOffsetX({
    required double t,
    required bool reverse,
    required bool startFromScrolled,
  }) {
    if (!startFromScrolled || reverse) return 0.0;
    final p = const Interval(0.0, 0.24, curve: Curves.easeOutCubic).transform(t);
    return 44.0 * (1.0 - p);
  }
}

/// Morphing neon card shell rendered inside `HomeToAccountsOverlay` during flight.
final class MorphingInstitutionCard extends StatelessWidget {
  const MorphingInstitutionCard({
    super.key,
    required this.snap,
    required this.group,
    required this.cardIndex,
    required this.radius,
    required this.targetWidth,
    required this.targetHeight,
    required this.contentOpacity,
  });

  final NoeAppSnapshot snap;
  final AccountGroupModel group;
  final int cardIndex;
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

    final miniOpacity = (1.0 - (contentOpacity * 1.6)).clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.surface,
          boxShadow: tokens.cardAmbientShadows(palette.glow),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            if (miniOpacity > 0.001)
              Opacity(
                opacity: miniOpacity,
                child: HomeMiniCardFace(group: group, cardIndex: cardIndex),
              ),
            Opacity(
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
          ],
        ),
      ),
    );
  }
}
