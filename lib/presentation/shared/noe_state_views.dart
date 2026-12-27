import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Isolated keyboard spacer: only this leaf widget rebuilds on IME frames (prevents lag).
final class NoeKeyboardSpacer extends StatelessWidget {
  const NoeKeyboardSpacer({super.key, this.extraBottom = 0});

  final double extraBottom;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    return SizedBox(height: inset + extraBottom);
  }
}

/// Standard empty state card supporting dark & light sheet surfaces.
final class NoeEmptyStateCard extends StatelessWidget {
  const NoeEmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.ctaLabel,
    this.onCta,
    this.isLightSurface = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? ctaLabel;
  final VoidCallback? onCta;
  final bool isLightSurface;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final light = tokens.lightSheet;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: isLightSurface ? light.bgSurface : dark.bgElevated,
        borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
        border: isLightSurface ? null : Border.all(color: dark.borderSubtle),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: isLightSurface ? light.bgSubtle : dark.bgCardSubtle,
              shape: BoxShape.circle,
              border: Border.all(
                color: isLightSurface ? light.borderSubtle : dark.borderSubtle,
              ),
            ),
            child: Icon(
              icon,
              size: 24,
              color: isLightSurface
                  ? light.textSecondary
                  : tokens.semantic.netPositiveDark,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: NoeTypography.listTitle(
              color: isLightSurface ? light.textPrimary : dark.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: NoeTypography.caption(
              color: isLightSurface ? light.textMuted : dark.textSecondary,
              size: 12,
            ),
          ),
          if (ctaLabel != null && onCta != null) ...<Widget>[
            const SizedBox(height: 16),
            NoePillButton(
              label: ctaLabel ?? '',
              onPressed: onCta,
              backgroundColor:
                  isLightSurface ? light.textPrimary : light.bgSurface,
              foregroundColor:
                  isLightSurface ? light.bgSurface : light.textPrimary,
            ),
          ],
        ],
      ),
    );
  }
}

/// Friendly error state card with retry CTA.
final class NoeErrorStateCard extends StatelessWidget {
  const NoeErrorStateCard({
    super.key,
    required this.title,
    required this.message,
    this.retryLabel = 'Try Again',
    this.onRetry,
  });

  final String title;
  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final s = context.noeTokens.semantic;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: s.errorSurfaceDark,
        borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
        border: Border.all(color: s.errorBorderDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.error_outline_rounded, size: 18, color: s.errorTextDark),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: NoeTypography.listTitle(color: s.errorTextDark, size: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: NoeTypography.caption(color: s.errorTextDark, size: 12),
          ),
          if (onRetry != null) ...<Widget>[
            const SizedBox(height: 12),
            NoePillButton(
              label: retryLabel,
              onPressed: onRetry,
              backgroundColor: s.statusErrorBg,
              foregroundColor: s.statusErrorText,
            ),
          ],
        ],
      ),
    );
  }
}

/// Standard dark surface input decoration (`radius.input: 14dp`).
InputDecoration noeDarkInputDecoration(
  BuildContext context, {
  required String hintText,
  String? labelText,
  bool isMono = false,
}) {
  final tokens = context.noeTokens;
  final dark = tokens.dark;
  final radius = BorderRadius.circular(NoeRadii.input);
  return InputDecoration(
    labelText: labelText,
    hintText: hintText,
    filled: true,
    fillColor: dark.bgCardSubtle,
    labelStyle: NoeTypography.caption(color: dark.textSecondary, size: 12),
    hintStyle: NoeTypography.body(color: dark.textMuted, size: 13),
    errorStyle: NoeTypography.caption(
      color: tokens.semantic.errorTextDark,
      size: 11,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: dark.borderSubtle),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: dark.borderSubtle),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: tokens.brandForHex('#38B6FF').surface),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: tokens.semantic.errorBorderDark),
    ),
  );
}

void showNoeFeedback(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final tokens = context.noeTokens;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 84),
        backgroundColor:
            isError ? tokens.semantic.errorSurfaceDark : tokens.dark.bgElevated,
        content: Text(
          message,
          style: NoeTypography.body(
            color: isError
                ? tokens.semantic.errorTextDark
                : tokens.dark.textPrimary,
            size: 13,
          ),
        ),
      ),
    );
}
