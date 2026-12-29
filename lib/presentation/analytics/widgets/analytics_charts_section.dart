import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/presentation/analytics/widgets/cashflow_trend_card.dart';
import 'package:noe/presentation/providers/analytics_calculator.dart';
import 'package:noe/presentation/shared/noe_cascade_reveal.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';

/// Category Doughnut Chart + Cashflow Trend Card with element cascade support.
final class AnalyticsChartsSection extends StatelessWidget {
  const AnalyticsChartsSection({
    super.key,
    required this.viewData,
    this.revealTick = 0,
  });

  final AnalyticsViewData viewData;
  final int revealTick;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final entries = viewData.payload.expenseByCategoryIdr.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final totalExpense = viewData.payload.expenseIdr;

    return Column(
      children: <Widget>[
        NoeCascadeReveal(
          index: 4,
          revealTick: revealTick,
          child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: dark.bgElevated,
            borderRadius: BorderRadius.circular(NoeRadii.institutionCard),
            border: Border.all(color: dark.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Spending by Category',
                style: NoeTypography.listTitle(color: dark.textPrimary),
              ),
              const SizedBox(height: 14),
              if (entries.isEmpty || totalExpense <= 0)
                const NoeEmptyStateCard(
                  icon: Icons.pie_chart_outline_rounded,
                  title: 'No spending in this period',
                  subtitle:
                      'Category breakdown appears once confirmed expenses are recorded.',
                )
              else ...<Widget>[
                SizedBox(
                  height: 185,
                  child: PieChart(
                    PieChartData(
                      centerSpaceRadius: 48,
                      sectionsSpace: 3,
                      sections: List<PieChartSectionData>.generate(
                        entries.length,
                        (i) => PieChartSectionData(
                          value: entries[i].value.toDouble(),
                          color: tokens.chartPalette[i % tokens.chartPalette.length],
                          radius: 34,
                          showTitle: false,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ...List<Widget>.generate(entries.length, (i) {
                  final e = entries[i];
                  final pct = ((e.value / totalExpense) * 100).round();
                  final swatch = tokens.chartPalette[i % tokens.chartPalette.length];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: swatch,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            e.key,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: NoeTypography.body(color: dark.textPrimary),
                          ),
                        ),
                        Text(
                          '$pct%',
                          style: NoeTypography.caption(
                            color: dark.textMuted,
                            tabular: true,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          CurrencyFormatter.formatIdr(e.value),
                          style: NoeTypography.listAmount(
                            color: dark.textPrimary,
                            size: 13,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
          ),
        ),
        const SizedBox(height: 16),
        NoeCascadeReveal(
          index: 5,
          revealTick: revealTick,
          child: CashflowTrendCard(buckets: viewData.trendBuckets),
        ),
      ],
    );
  }
}
