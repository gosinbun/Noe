import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/presentation/providers/analytics_calculator.dart';

/// Grafik Batang Tren Pengeluaran vs Pemasukan (`fl_chart`).
final class CashflowTrendCard extends StatelessWidget {
  const CashflowTrendCard({super.key, required this.buckets});

  final List<TrendBucket> buckets;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    var maxVal = 0;
    for (final b in buckets) {
      if (b.expenseIdr > maxVal) maxVal = b.expenseIdr;
      if (b.incomeIdr > maxVal) maxVal = b.incomeIdr;
    }
    final maxY = maxVal > 0 ? (maxVal * 1.18) : 100000.0;

    return Container(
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Text(
                  'Spending vs Income Trend',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NoeTypography.listTitle(color: dark.textPrimary),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _dot(context, tokens.chartPalette[0], 'Out'),
                  const SizedBox(width: 10),
                  _dot(context, tokens.chartPalette[1], 'In'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 190,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                gridData: FlGridData(
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(
                    color: dark.borderSubtle,
                    strokeWidth: 1,
                  ),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        final idx = value.toInt();
                        if (idx < 0 || idx >= buckets.length) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            buckets[idx].label,
                            style: NoeTypography.caption(color: dark.textSecondary),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 42,
                      getTitlesWidget: (value, _) => Text(
                        CurrencyFormatter.formatCompactAxis(value),
                        style: NoeTypography.caption(
                          color: dark.textMuted,
                          size: 10,
                          tabular: true,
                        ),
                      ),
                    ),
                  ),
                ),
                barGroups: List<BarChartGroupData>.generate(buckets.length, (i) {
                  return BarChartGroupData(
                    x: i,
                    barsSpace: 4,
                    barRods: <BarChartRodData>[
                      BarChartRodData(
                        toY: buckets[i].expenseIdr.toDouble(),
                        width: 10,
                        borderRadius: BorderRadius.circular(4),
                        color: tokens.chartPalette[0],
                      ),
                      BarChartRodData(
                        toY: buckets[i].incomeIdr.toDouble(),
                        width: 10,
                        borderRadius: BorderRadius.circular(4),
                        color: tokens.chartPalette[1],
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(BuildContext context, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: NoeTypography.caption(color: context.noeTokens.dark.textSecondary),
        ),
      ],
    );
  }
}
