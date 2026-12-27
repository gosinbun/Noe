import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

export 'package:noe/presentation/home/widgets/pending_review_bubble.dart';

/// Official Noe Loop Horizontal Lockup for the top-left of Home Dark Header.
final class NoeBrandLogo extends StatelessWidget {
  const NoeBrandLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Noe',
      image: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
        child: Image.asset(
          'assets/branding/noe-logo-horizontal-white.png',
          height: 22,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
  }
}

/// Listener disconnected warning banner (only shown when listener is unhealthy).
final class NoeListenerAlertBanner extends StatelessWidget {
  const NoeListenerAlertBanner({
    super.key,
    required this.onFixListener,
  });

  final VoidCallback onFixListener;

  @override
  Widget build(BuildContext context) {
    final s = context.noeTokens.semantic;
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: s.errorSurfaceDark,
        borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
        border: Border.all(color: s.errorBorderDark),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.warning_amber_rounded, color: s.errorTextDark, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Notification Listener Disconnected',
                  style: NoeTypography.listTitle(color: s.errorTextDark, size: 12),
                ),
                Text(
                  'Check Battery Saver or Restricted Settings.',
                  style: NoeTypography.caption(color: s.errorTextDark),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          NoePillButton(
            label: 'Fix',
            backgroundColor: s.statusErrorBg,
            foregroundColor: s.statusErrorText,
            onPressed: onFixListener,
          ),
        ],
      ),
    );
  }
}

/// Clean dual rounded cards for Income & Transfers on Home Dark Header (no +/-/⇄ prefix symbols).
final class NoeCashflowDualCards extends StatelessWidget {
  const NoeCashflowDualCards({
    super.key,
    required this.snapshot,
    required this.onTapIncome,
    required this.onTapTransfers,
  });

  final NoeAppSnapshot snapshot;
  final VoidCallback onTapIncome;
  final VoidCallback onTapTransfers;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    return Row(
      children: <Widget>[
        Expanded(
          child: _MetricCard(
            label: 'Income',
            value: CurrencyFormatter.formatIdr(snapshot.monthConfirmedIncome),
            icon: Icons.south_west_rounded,
            iconColor: tokens.semantic.netPositiveDark,
            valueColor: tokens.dark.textPrimary,
            onTap: onTapIncome,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MetricCard(
            label: 'Transfers',
            value: CurrencyFormatter.formatIdr(snapshot.monthConfirmedTransfer),
            icon: Icons.swap_horiz_rounded,
            iconColor: tokens.brandForHex('#38B6FF').surface,
            valueColor: tokens.dark.amountTransfer,
            onTap: onTapTransfers,
          ),
        ),
      ],
    );
  }
}

final class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.valueColor,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color valueColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = context.noeTokens.dark;
    final radius = BorderRadius.circular(NoeRadii.surfaceCard);
    return Material(
      color: dark.bgElevated,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: dark.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: dark.bgCardSubtle,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 15, color: iconColor),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NoeTypography.caption(
                        color: dark.textSecondary,
                        size: 12,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  style: NoeTypography.listAmount(color: valueColor, size: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
