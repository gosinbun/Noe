import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/shell/widgets/home_to_accounts_overlay.dart';
import 'package:noe/presentation/shell/widgets/settings_reveal_overlay.dart';

/// Applies a 3D Depth Push (`scale: 0.95`, dim `brightness: 0.75`, `blur: 2px`)
/// to the outgoing page behind the expanding Settings circular ripple.
final class ShellDepthPushHost extends StatelessWidget {
  const ShellDepthPushHost({
    super.key,
    required this.progressListenable,
    required this.child,
  });

  final ValueNotifier<double> progressListenable;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bgCanvas = context.noeTokens.dark.bgCanvas;
    return ValueListenableBuilder<double>(
      valueListenable: progressListenable,
      builder: (context, t, inner) {
        if (t <= 0.001) return inner ?? child;
        final scale = 1.0 - (0.05 * t);
        final blurSigma = 2.0 * t;
        final dimAlpha = (0.25 * t).clamp(0.0, 0.25);

        return IgnorePointer(
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.center,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: blurSigma,
                sigmaY: blurSigma,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  inner ?? child,
                  ColoredBox(color: bgCanvas.withValues(alpha: dimAlpha)),
                ],
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// Renders whichever shell-level overlay transition is currently active
/// (`Home <-> Accounts` card flight or `Settings` layered circular ripple reveal).
final class ShellTransitionLayer extends ConsumerWidget {
  const ShellTransitionLayer({
    super.key,
    required this.settingsRippleProgress,
    required this.onGoBranch,
  });

  final ValueNotifier<double> settingsRippleProgress;
  final ValueChanged<int> onGoBranch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final continuity = ref.watch(cardContinuityProvider);
    final settingsReveal = ref.watch(settingsRevealProvider);

    if (continuity.active) {
      return HomeToAccountsOverlay(
        key: ValueKey<int>(continuity.flightId),
        reverse: continuity.reverse,
        sourceRect: continuity.sourceRect,
        initialAccountRects: continuity.initialAccountRects,
        onSwitchTargetBranch: () => onGoBranch(continuity.reverse ? 1 : 2),
        onCompleted: () => ref.read(cardContinuityProvider.notifier).finish(),
      );
    }
    if (settingsReveal.active) {
      return SettingsRevealOverlay(
        key: ValueKey<int>(settingsReveal.revealId),
        origin: settingsReveal.origin,
        progressNotifier: settingsRippleProgress,
        onCompleted: () {
          onGoBranch(3);
          ref.read(settingsRevealProvider.notifier).finish();
        },
      );
    }
    return const SizedBox.shrink();
  }
}
