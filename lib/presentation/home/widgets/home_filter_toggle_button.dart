import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';

/// Animated circular filter toggle button (`tune` <-> `close`) for Home Transactions sheet.
final class HomeFilterToggleButton extends StatelessWidget {
  const HomeFilterToggleButton({
    super.key,
    required this.isOpen,
    required this.hasActiveFilter,
    required this.duration,
    required this.onTap,
  });

  final bool isOpen;
  final bool hasActiveFilter;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final light = context.noeTokens.lightSheet;
    final highlighted = isOpen || hasActiveFilter;

    return Tooltip(
      message: 'Toggle transaction filters',
      child: Semantics(
        button: true,
        label: 'Toggle transaction filters',
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: NoeSpacing.minTouchTarget,
              minHeight: NoeSpacing.minTouchTarget,
            ),
            child: Center(
              child: AnimatedContainer(
                duration: duration,
                curve: NoeMotion.morphCurve,
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: highlighted ? light.textPrimary : light.bgSubtle,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: highlighted ? light.textPrimary : light.borderSubtle,
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: duration,
                  switchInCurve: NoeMotion.morphCurve,
                  switchOutCurve: NoeMotion.navCurve,
                  transitionBuilder: (child, anim) => RotationTransition(
                    turns: Tween<double>(begin: 0.75, end: 1.0).animate(anim),
                    child: ScaleTransition(
                      scale: anim,
                      child: FadeTransition(opacity: anim, child: child),
                    ),
                  ),
                  child: Icon(
                    isOpen ? Icons.close_rounded : Icons.tune_rounded,
                    key: ValueKey<bool>(isOpen),
                    size: 20,
                    color: highlighted ? light.bgSurface : light.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
