import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';

export 'package:noe/presentation/shared/noe_shimmer_bar.dart';

enum NoeBadgeTone { active, pending, error, info }

/// Circular icon button guaranteeing a minimum 48×48dp hit target.
final class NoeIconButton extends StatelessWidget {
  const NoeIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.backgroundColor,
    this.borderColor,
    this.iconColor,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? iconColor;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: NoeSpacing.minTouchTarget,
              minHeight: NoeSpacing.minTouchTarget,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: backgroundColor ?? tokens.dark.bgElevated,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: borderColor ?? tokens.dark.borderSubtle,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: iconColor ?? tokens.dark.textPrimary,
                  ),
                ),
                if (badgeCount > 0)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.semantic.badgeCounterBg,
                        borderRadius: BorderRadius.circular(NoeRadii.pill),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        badgeCount > 99 ? '99+' : '$badgeCount',
                        style: NoeTypography.caption(
                          color: tokens.semantic.badgeCounterText,
                          size: 10,
                          weight: FontWeight.w700,
                          tabular: true,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Full pill action button with minimum 48dp touch height.
final class NoePillButton extends StatelessWidget {
  const NoePillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final bg = backgroundColor ?? tokens.lightSheet.bgSurface;
    final fg = foregroundColor ?? tokens.lightSheet.textPrimary;

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bg,
        foregroundColor: fg,
        disabledBackgroundColor: tokens.dark.bgCardSubtle,
        disabledForegroundColor: tokens.dark.textMuted,
        elevation: 0,
        minimumSize: Size(expanded ? double.infinity : 48, NoeSpacing.minTouchTarget),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        tapTargetSize: MaterialTapTargetSize.padded,
        shape: StadiumBorder(
          side: borderColor == null
              ? BorderSide.none
              : BorderSide(color: borderColor ?? tokens.dark.borderSubtle),
        ),
      ),
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 17),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NoeTypography.caption(
                color: onPressed == null ? tokens.dark.textMuted : fg,
                size: 12,
                weight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Clean minimal status indicator (semantic dot + refined label, zero harsh pastel pill box).
final class NoeStatusBadge extends StatelessWidget {
  const NoeStatusBadge({
    super.key,
    required this.label,
    required this.tone,
  });

  final String label;
  final NoeBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final s = tokens.semantic;
    final (dotColor, textColor) = switch (tone) {
      NoeBadgeTone.active => (s.netPositiveDark, s.netPositiveDark),
      NoeBadgeTone.pending => (s.confirmHighlight, s.warningTextDark),
      NoeBadgeTone.error => (s.badgeCounterBg, s.errorTextDark),
      NoeBadgeTone.info => (
        tokens.brandForHex('#38B6FF').surface,
        tokens.brandForHex('#60C5FF').surface,
      ),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NoeTypography.caption(
              color: textColor,
              size: 11,
              weight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
