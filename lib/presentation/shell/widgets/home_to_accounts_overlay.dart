import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/presentation/home/widgets/edge_peeking_card_stack.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_responsive_frame.dart';
import 'package:noe/presentation/shell/widgets/morphing_institution_card.dart';

/// True shared-element continuity overlay bridging Home's right-edge peeking stack
/// seamlessly into Accounts & Pockets:
/// Frame 1 (0%): Exact Home peeking slices lifted directly off Home Screen.
/// Frame 2 (42%): Full-width cards stacked vertically while Home fades to obsidian behind them.
/// Frame 3 (100%): Stacked cards unfold smoothly downward into AccountsScreen's live slots.
final class HomeToAccountsOverlay extends ConsumerStatefulWidget {
  const HomeToAccountsOverlay({
    super.key,
    required this.sourceRect,
    required this.onSwitchToAccountsBranch,
    required this.onCompleted,
  });

  final Rect? sourceRect;
  final VoidCallback onSwitchToAccountsBranch;
  final VoidCallback onCompleted;

  @override
  ConsumerState<HomeToAccountsOverlay> createState() =>
      _HomeToAccountsOverlayState();
}

class _HomeToAccountsOverlayState extends ConsumerState<HomeToAccountsOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 780),
  );
  bool _switchedBranch = false;
  List<Rect?> _measuredTargetRects = <Rect?>[null, null, null];

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onTick);
    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        widget.onCompleted();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        widget.onSwitchToAccountsBranch();
        widget.onCompleted();
        return;
      }
      _ctrl.forward();
    });
  }

  void _onTick() {
    if (!_switchedBranch && _ctrl.value >= 0.38) {
      _switchedBranch = true;
      widget.onSwitchToAccountsBranch();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final captured = List<Rect?>.generate(
          3,
          (i) => NoeCardAnchorKeys.captureRect(
            NoeCardAnchorKeys.accountSlotKeys[i],
          ),
        );
        if (captured.any((r) => r != null)) {
          setState(() => _measuredTargetRects = captured);
        }
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    if (appState is! UiData<NoeAppSnapshot>) return const SizedBox.shrink();

    final snap = appState.value;
    final topGroups = snap.visibleAccountGroups.take(3).toList();
    if (topGroups.isEmpty) return const SizedBox.shrink();

    final tokens = context.noeTokens;
    final mq = MediaQuery.of(context);
    final screen = mq.size;
    final safeTop = mq.padding.top;
    final frameW = screen.width < NoeSpacing.maxContentWidth
        ? screen.width
        : NoeSpacing.maxContentWidth;
    final frameLeft = (screen.width - frameW) / 2;
    final gutter = NoeResponsiveFrame.gutterForWidth(frameW);
    final fallbackCardLeft = frameLeft + gutter;
    final fallbackCardW = frameW - (gutter * 2);
    const fallbackCardH = 248.0;
    const fallbackGap = 16.0;
    final fallbackTop0 = safeTop + 16 + 48 + 18;
    final defaultDeckW = EdgePeekingCardStack.cardWidth +
        ((topGroups.length - 1) * EdgePeekingCardStack.cardStepX);
    final startBase = widget.sourceRect ??
        Rect.fromLTWH(
          fallbackCardLeft + fallbackCardW - defaultDeckW,
          safeTop + 116,
          defaultDeckW,
          EdgePeekingCardStack.deckHeight,
        );

    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            final t = _ctrl.value;
            final veilOpacity = t <= 0.38
                ? const Interval(0.0, 0.38, curve: Curves.easeInOut).transform(t)
                : 1.0 -
                    const Interval(0.40, 0.62, curve: Curves.easeOut).transform(t);
            final p1 = const Interval(
              0.0,
              0.44,
              curve: Curves.easeOutCubic,
            ).transform(t);
            final contentOpacity = const Interval(
              0.20,
              0.52,
              curve: Curves.easeOut,
            ).transform(t);

            final count = topGroups.length;
            final paintOrder = List<int>.generate(count, (k) => count - 1 - k);

            return Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                if (veilOpacity > 0.001)
                  Positioned.fill(
                    child: ColoredBox(
                      color: tokens.dark.bgCanvas.withValues(alpha: veilOpacity),
                    ),
                  ),
                ...paintOrder.map((i) {
                  final targetRect = _measuredTargetRects[i] ??
                      Rect.fromLTWH(
                        fallbackCardLeft,
                        fallbackTop0 + (i * (fallbackCardH + fallbackGap)),
                        fallbackCardW,
                        fallbackCardH,
                      );
                  final slot0Top = _measuredTargetRects[0]?.top ?? fallbackTop0;

                  // Frame 1: Exact full-rounded mini-cards sitting inside Home Hero.
                  final insetY = i * EdgePeekingCardStack.cardStepY;
                  final frame1Rect = Rect.fromLTWH(
                    startBase.left + (i * EdgePeekingCardStack.cardStepX),
                    startBase.top + insetY,
                    EdgePeekingCardStack.cardWidth,
                    startBase.height - (insetY * 2),
                  );

                  // Frame 2: Full-width cards stacked vertically (28dp vertical step).
                  final stackScale = 1.0 - (i * 0.035);
                  final stackW = targetRect.width * stackScale;
                  final frame2Rect = Rect.fromLTWH(
                    targetRect.left + ((targetRect.width - stackW) / 2),
                    slot0Top + (i * 28.0),
                    stackW,
                    targetRect.height,
                  );

                  // Frame 3: Smooth downward unfold into exact Accounts slots.
                  final p2 = Interval(
                    i == 0 ? 0.40 : (i == 1 ? 0.42 : 0.48),
                    i == 0 ? 0.72 : (i == 1 ? 0.90 : 1.00),
                    curve: NoeMotion.morphCurve,
                  ).transform(t);

                  final rect12 = Rect.lerp(frame1Rect, frame2Rect, p1) ?? frame2Rect;
                  final curRect = Rect.lerp(rect12, targetRect, p2) ?? targetRect;
                  final radius = lerpDouble(
                        EdgePeekingCardStack.cardRadius,
                        NoeRadii.institutionCard,
                        p1,
                      ) ??
                      NoeRadii.institutionCard;

                  return Positioned.fromRect(
                    rect: curRect,
                    child: MorphingInstitutionCard(
                      snap: snap,
                      group: topGroups[i],
                      radius: radius,
                      targetWidth: targetRect.width,
                      targetHeight: targetRect.height,
                      contentOpacity: contentOpacity,
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }
}
