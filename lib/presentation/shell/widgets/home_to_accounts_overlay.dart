import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shell/widgets/morphing_institution_card.dart';

/// Bidirectional shared-element continuity overlay between Home <-> Accounts & Pockets.
/// Always resets target screen scroll to top behind the dark veil at `t = 0.38`
/// so cards always unfold and land smoothly even when either tab was scrolled down.
final class HomeToAccountsOverlay extends ConsumerStatefulWidget {
  const HomeToAccountsOverlay({
    super.key,
    required this.reverse,
    required this.sourceRect,
    required this.initialAccountRects,
    required this.onSwitchTargetBranch,
    required this.onCompleted,
  });

  final bool reverse;
  final Rect? sourceRect;
  final List<Rect?>? initialAccountRects;
  final VoidCallback onSwitchTargetBranch;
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
    value: widget.reverse ? 1.0 : 0.0,
  );
  bool _switchedBranch = false;
  late Rect? _homePeekRect = widget.sourceRect;
  late List<Rect?> _accountRects = widget.initialAccountRects != null
      ? List<Rect?>.from(widget.initialAccountRects ?? const <Rect?>[])
      : <Rect?>[null, null, null];

  bool get _startFromScrolled => widget.reverse
      ? widget.initialAccountRects == null
      : widget.sourceRect == null;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_onTick);
    _ctrl.addStatusListener((status) {
      final done = widget.reverse
          ? status == AnimationStatus.dismissed
          : status == AnimationStatus.completed;
      if (done && mounted) widget.onCompleted();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        widget.onSwitchTargetBranch();
        widget.onCompleted();
        return;
      }
      widget.reverse ? _ctrl.reverse() : _ctrl.forward();
    });
  }

  void _onTick() {
    if (_switchedBranch) return;
    final crossed = widget.reverse ? _ctrl.value <= 0.38 : _ctrl.value >= 0.38;
    if (!crossed) return;

    _switchedBranch = true;
    if (widget.reverse) {
      NoeShellScrollHooks.resetHomeToTop();
    } else {
      NoeShellScrollHooks.resetAccountsToTop();
    }
    widget.onSwitchTargetBranch();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final mq = MediaQuery.of(context);
      final screenH = mq.size.height;
      final safeTop = mq.padding.top;
      if (widget.reverse) {
        NoeShellScrollHooks.resetHomeToTop();
        final homeRect = NoeCardAnchorKeys.captureRect(NoeCardAnchorKeys.homePeekKey);
        if (homeRect != null &&
            homeRect.top >= safeTop - 4 &&
            homeRect.bottom <= screenH - 40) {
          setState(() => _homePeekRect = homeRect);
        }
      } else {
        NoeShellScrollHooks.resetAccountsToTop();
        final captured = List<Rect?>.generate(
          3,
          (i) => NoeCardAnchorKeys.captureRect(NoeCardAnchorKeys.accountSlotKeys[i]),
        );
        final first = captured[0];
        if (first != null && first.top >= safeTop - 12 && first.top < screenH) {
          setState(() => _accountRects = captured);
        }
      }
    });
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
    final bounds = CardFlightCurves.computeBounds(
      screen: mq.size,
      safeTop: mq.padding.top,
      cardCount: topGroups.length,
      homePeekRect: _homePeekRect,
    );

    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            final t = _ctrl.value;
            final veilOpacity = CardFlightCurves.veilOpacity(
              t: t,
              reverse: widget.reverse,
              startFromScrolled: _startFromScrolled,
            );
            final deckOpacity = CardFlightCurves.deckOpacity(
              t: t,
              reverse: widget.reverse,
              startFromScrolled: _startFromScrolled,
            );
            final entryShiftX = CardFlightCurves.scrolledEntryOffsetX(
              t: t,
              reverse: widget.reverse,
              startFromScrolled: _startFromScrolled,
            );
            final p1 = const Interval(0.0, 0.44, curve: Curves.easeOutCubic).transform(t);
            final contentOpacity =
                const Interval(0.20, 0.52, curve: Curves.easeOut).transform(t);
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
                  final pose = CardFlightCurves.interpolateCard(
                    index: i,
                    t: t,
                    p1: p1,
                    entryShiftX: entryShiftX,
                    startBase: bounds.startBase,
                    accountRects: _accountRects,
                    fallbackCardLeft: bounds.fallbackCardLeft,
                    fallbackCardW: bounds.fallbackCardW,
                    fallbackTop0: bounds.fallbackTop0,
                  );
                  return Positioned.fromRect(
                    rect: pose.rect,
                    child: Opacity(
                      opacity: deckOpacity.clamp(0.0, 1.0),
                      child: MorphingInstitutionCard(
                        snap: snap,
                        group: topGroups[i],
                        cardIndex: i,
                        radius: pose.radius,
                        targetWidth: pose.targetWidth,
                        targetHeight: pose.targetHeight,
                        contentOpacity: contentOpacity,
                      ),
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
