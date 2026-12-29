import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/presentation/shared/noe_cascade_reveal.dart';

/// Pill period switcher (`Week | Month | Year`) with sliding focus & 2×2 KPI Grid on Analytics.
final class AnalyticsKpiHeader extends StatelessWidget {
  const AnalyticsKpiHeader({
    super.key,
    required this.selectedPeriod,
    required this.onSelectPeriod,
    required this.expenseIdr,
    required this.incomeIdr,
    required this.netCashflowIdr,
    required this.transferIdr,
    this.revealTick = 0,
  });

  final AiPeriodType selectedPeriod;
  final ValueChanged<AiPeriodType> onSelectPeriod;
  final int expenseIdr;
  final int incomeIdr;
  final int netCashflowIdr;
  final int transferIdr;
  final int revealTick;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final netColor = netCashflowIdr >= 0
        ? tokens.semantic.netPositiveDark
        : tokens.semantic.netNegativeDark;
    const options = <(AiPeriodType, String)>[
      (AiPeriodType.weekly, 'Week'),
      (AiPeriodType.monthly, 'Month'),
      (AiPeriodType.yearly, 'Year'),
    ];
    final activeIdx = options.indexWhere((o) => o.$1 == selectedPeriod).clamp(0, 2);
    final slideDur = NoeMotion.effective(context, NoeMotion.navSlideFocus);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        NoeCascadeReveal(
          index: 0,
          revealTick: revealTick,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Analytics', style: NoeTypography.screenTitle(color: dark.textPrimary)),
              Text(
                'Charts, separate transfers & Gemini AI',
                style: NoeTypography.caption(color: dark.textSecondary, size: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        NoeCascadeReveal(
          index: 1,
          revealTick: revealTick,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: dark.bgElevated,
              borderRadius: BorderRadius.circular(NoeRadii.pill),
              border: Border.all(color: dark.borderSubtle),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final slotW = constraints.maxWidth / options.length;
                return SizedBox(
                  height: NoeSpacing.minTouchTarget,
                  child: Stack(
                    children: <Widget>[
                      AnimatedPositioned(
                        duration: slideDur,
                        curve: NoeMotion.morphCurve,
                        left: activeIdx * slotW,
                        top: 0,
                        width: slotW,
                        height: NoeSpacing.minTouchTarget,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: tokens.lightSheet.bgSurface,
                            borderRadius: BorderRadius.circular(NoeRadii.pill),
                          ),
                        ),
                      ),
                      Row(
                        children: options.map((opt) {
                          final active = opt.$1 == selectedPeriod;
                          return Expanded(
                            child: InkWell(
                              onTap: () => onSelectPeriod(opt.$1),
                              borderRadius: BorderRadius.circular(NoeRadii.pill),
                              child: Center(
                                child: Text(
                                  opt.$2,
                                  style: NoeTypography.caption(
                                    color: active
                                        ? tokens.lightSheet.textPrimary
                                        : dark.textSecondary,
                                    size: 12,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        NoeCascadeReveal(
          index: 2,
          revealTick: revealTick,
          child: Row(
            children: <Widget>[
              Expanded(
                child: _KpiTile(
                  label: 'Spending',
                  value: CurrencyFormatter.formatIdr(expenseIdr),
                  valueColor: dark.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KpiTile(
                  label: 'Income',
                  value: CurrencyFormatter.formatIdr(incomeIdr),
                  valueColor: dark.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        NoeCascadeReveal(
          index: 3,
          revealTick: revealTick,
          child: Row(
            children: <Widget>[
              Expanded(
                child: _KpiTile(
                  label: 'Net Cashflow',
                  value: CurrencyFormatter.formatNetIdr(netCashflowIdr),
                  valueColor: netColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _KpiTile(
                  label: 'Transfers',
                  value: CurrencyFormatter.formatIdr(transferIdr),
                  valueColor: dark.amountTransfer,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final dark = context.noeTokens.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark.bgElevated,
        borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
        border: Border.all(color: dark.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: NoeTypography.caption(color: dark.textSecondary)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: NoeTypography.listAmount(color: valueColor, size: 15),
            ),
          ),
        ],
      ),
    );
  }
}
