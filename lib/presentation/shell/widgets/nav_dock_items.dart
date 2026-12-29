import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';

/// Individual icon slot inside the left 3-tab floating pill capsule.
final class DockTabSlot extends StatelessWidget {
  const DockTabSlot({
    super.key,
    required this.width,
    required this.height,
    required this.icon,
    required this.label,
    required this.isActive,
    required this.duration,
    required this.onTap,
  });

  final double width;
  final double height;
  final IconData icon;
  final String label;
  final bool isActive;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final targetColor = isActive
        ? tokens.lightSheet.textPrimary
        : tokens.dark.navIconInactive;

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: isActive,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(NoeRadii.pill),
          child: SizedBox(
            width: width,
            height: height,
            child: Center(
              child: TweenAnimationBuilder<Color?>(
                duration: duration,
                curve: NoeMotion.morphCurve,
                tween: ColorTween(end: targetColor),
                builder: (_, color, _) => Icon(
                  icon,
                  size: 22,
                  color: color ?? targetColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Separated circular Settings button floating next to the 3-tab pill capsule.
final class SeparatedSettingsCircle extends StatelessWidget {
  const SeparatedSettingsCircle({
    super.key,
    required this.isActive,
    required this.duration,
    required this.onTap,
  });

  final bool isActive;
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final targetColor = isActive
        ? tokens.lightSheet.textPrimary
        : tokens.dark.navIconInactive;

    return Tooltip(
      message: 'Settings',
      child: Semantics(
        button: true,
        selected: isActive,
        label: 'Settings',
        child: Container(
          key: NoeCardAnchorKeys.settingsButtonKey,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: tokens.dark.navCapsule,
            shape: BoxShape.circle,
            border: Border.all(color: tokens.dark.borderSubtle),
            boxShadow: tokens.floatingNavShadows,
          ),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: NoeSpacing.minTouchTarget,
              height: NoeSpacing.minTouchTarget,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  AnimatedScale(
                    duration: duration,
                    curve: NoeMotion.morphCurve,
                    scale: isActive ? 1.0 : 0.65,
                    child: AnimatedOpacity(
                      duration: duration,
                      curve: NoeMotion.morphCurve,
                      opacity: isActive ? 1.0 : 0.0,
                      child: Container(
                        width: NoeSpacing.minTouchTarget,
                        height: NoeSpacing.minTouchTarget,
                        decoration: BoxDecoration(
                          color: tokens.lightSheet.bgSurface,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  TweenAnimationBuilder<Color?>(
                    duration: duration,
                    curve: NoeMotion.morphCurve,
                    tween: ColorTween(end: targetColor),
                    builder: (_, color, _) => Icon(
                      Icons.settings_rounded,
                      size: 22,
                      color: color ?? targetColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
