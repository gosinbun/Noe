import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/presentation/home/widgets/edge_peeking_card_stack.dart';
import 'package:noe/presentation/home/widgets/noe_hero_banners.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_cascade_reveal.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Dark Obsidian Home Header: Top-Left Official Noe Logo + Center Month Switcher + Bell + Hero.
final class NoeHeroHeader extends StatelessWidget {
  const NoeHeroHeader({
    super.key,
    required this.snapshot,
    required this.gutter,
    required this.onOpenInbox,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onQuickManual,
    required this.onQuickAi,
    required this.onOpenAccountsMorph,
    required this.onFixListener,
    required this.onTapIncomeCard,
    required this.onTapTransfersCard,
    this.revealTick = 0,
  });

  final NoeAppSnapshot snapshot;
  final double gutter;
  final VoidCallback onOpenInbox;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onQuickManual;
  final VoidCallback onQuickAi;
  final VoidCallback onOpenAccountsMorph;
  final VoidCallback onFixListener;
  final VoidCallback onTapIncomeCard;
  final VoidCallback onTapTransfersCard;
  final int revealTick;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          color: dark.bgCanvas,
          gradient: RadialGradient(
            center: const Alignment(0.76, -0.55),
            radius: 0.95,
            colors: <Color>[dark.heroGlowMint, dark.heroGlowBlue, dark.bgCanvas],
            stops: const <double>[0.0, 0.45, 1.0],
          ),
        ),
        padding: EdgeInsets.fromLTRB(gutter, 14, gutter, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            NoeCascadeReveal(
              index: 0,
              revealTick: revealTick,
              child: _buildTopBar(context),
            ),
            if (!snapshot.listenerHealth.isHealthy)
              NoeListenerAlertBanner(onFixListener: onFixListener),
            const SizedBox(height: 14),
            NoeCascadeReveal(
              index: 1,
              revealTick: revealTick,
              child: _buildHeroRow(context),
            ),
            const SizedBox(height: 16),
            NoeCascadeReveal(
              index: 2,
              revealTick: revealTick,
              child: _buildQuickActionsRow(context),
            ),
            const SizedBox(height: 14),
            NoeCascadeReveal(
              index: 3,
              revealTick: revealTick,
              child: NoeCashflowDualCards(
                snapshot: snapshot,
                onTapIncome: onTapIncomeCard,
                onTapTransfers: onTapTransfersCard,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final dark = context.noeTokens.dark;
    return Row(
      children: <Widget>[
        const NoeBrandLogo(),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              NoeIconButton(
                icon: Icons.chevron_left_rounded,
                tooltip: 'Previous month',
                backgroundColor: dark.transparent,
                borderColor: dark.transparent,
                iconColor: dark.textSecondary,
                onPressed: onPrevMonth,
              ),
              Flexible(
                child: Text(
                  CurrencyFormatter.formatShortMonthYear(snapshot.selectedMonth),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NoeTypography.caption(
                    color: dark.textSecondary,
                    size: 12,
                    weight: FontWeight.w700,
                    tabular: true,
                  ),
                ),
              ),
              NoeIconButton(
                icon: Icons.chevron_right_rounded,
                tooltip: 'Next month',
                backgroundColor: dark.transparent,
                borderColor: dark.transparent,
                iconColor: dark.textSecondary,
                onPressed: onNextMonth,
              ),
            ],
          ),
        ),
        NoeIconButton(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Open Inbox & Queue',
          badgeCount: snapshot.totalInboxAttention,
          onPressed: onOpenInbox,
        ),
      ],
    );
  }

  Widget _buildHeroRow(BuildContext context) {
    final dark = context.noeTokens.dark;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Total spending • ${snapshot.monthConfirmedCount} tx',
                  style: NoeTypography.caption(
                    color: dark.textSecondary,
                    size: 12,
                    tabular: true,
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    CurrencyFormatter.formatIdr(snapshot.monthConfirmedExpense),
                    style: NoeTypography.heroAmount(color: dark.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),
        EdgePeekingCardStack(
          topGroups: snapshot.visibleAccountGroups,
          onTap: onOpenAccountsMorph,
        ),
      ],
    );
  }

  Widget _buildQuickActionsRow(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    return Row(
      children: <Widget>[
        Expanded(
          child: NoePillButton(
            label: 'Add Manual',
            icon: Icons.add_rounded,
            expanded: true,
            backgroundColor: tokens.lightSheet.bgSurface,
            foregroundColor: tokens.lightSheet.textPrimary,
            onPressed: onQuickManual,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: NoePillButton(
            label: 'AI Summary',
            icon: Icons.auto_awesome_rounded,
            expanded: true,
            backgroundColor: dark.bgCardSubtle,
            foregroundColor: dark.textPrimary,
            borderColor: dark.borderSubtle,
            onPressed: onQuickAi,
          ),
        ),
      ],
    );
  }
}
