import 'package:noe/core/utils/hash_utils.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';

/// Bucket tren grafik batang Pengeluaran vs Pemasukan.
final class TrendBucket {
  const TrendBucket({
    required this.label,
    required this.expenseIdr,
    required this.incomeIdr,
  });

  final String label;
  final int expenseIdr;
  final int incomeIdr;
}

/// Model siap-render untuk layar `AnalyticsScreen`.
final class AnalyticsViewData {
  const AnalyticsViewData({
    required this.periodType,
    required this.periodStart,
    required this.periodEnd,
    required this.payload,
    required this.payloadHash,
    required this.trendBuckets,
    required this.transfers,
  });

  final AiPeriodType periodType;
  final DateTime periodStart;
  final DateTime periodEnd;
  final AnonymizedSummaryPayload payload;
  final String payloadHash;
  final List<TrendBucket> trendBuckets;
  final List<TransactionModel> transfers;
}

/// Kalkulator murni agregasi analisis & `AnonymizedSummaryPayload` (0 logika di `build()`).
final class AnalyticsCalculator {
  const AnalyticsCalculator._();

  static AnalyticsViewData compute(NoeAppSnapshot snap, AiPeriodType period) {
    final (start, end, prevStart, prevEnd, label) = _periodBounds(
      snap.selectedMonth,
      period,
    );
    final confirmed = snap.allTransactions
        .where((t) => t.status == TransactionStatus.confirmed)
        .toList();
    final inPeriod = confirmed
        .where((t) => !t.occurredAt.isBefore(start) && !t.occurredAt.isAfter(end))
        .toList();
    final prevExpense = confirmed
        .where(
          (t) =>
              t.type == TransactionType.expense &&
              !t.occurredAt.isBefore(prevStart) &&
              !t.occurredAt.isAfter(prevEnd),
        )
        .fold(0, (sum, t) => sum + (t.amountIdr ?? 0));

    final byCat = <String, int>{};
    var expense = 0;
    var income = 0;
    var transfer = 0;
    var expenseCount = 0;
    final transfers = <TransactionModel>[];

    for (final tx in inPeriod) {
      final amt = tx.amountIdr ?? 0;
      if (tx.type == TransactionType.expense) {
        expense += amt;
        expenseCount += 1;
        final catName = snap.categoryById(tx.categoryId)?.name ?? 'Other';
        byCat[catName] = (byCat[catName] ?? 0) + amt;
      } else if (tx.type == TransactionType.income) {
        income += amt;
      } else {
        transfer += amt;
        transfers.add(tx);
      }
    }

    final changePct = prevExpense > 0
        ? double.parse((((expense - prevExpense) / prevExpense) * 100).toStringAsFixed(1))
        : null;

    final payload = AnonymizedSummaryPayload(
      period: label,
      periodType: period,
      expenseIdr: expense,
      incomeIdr: income,
      netCashflowIdr: income - expense,
      internalTransfersExcludedIdr: transfer,
      expenseTransactionCount: expenseCount,
      expenseChangePctVsPrevPeriod: changePct,
      expenseByCategoryIdr: byCat,
    );
    return AnalyticsViewData(
      periodType: period,
      periodStart: start,
      periodEnd: end,
      payload: payload,
      payloadHash: HashUtils.canonicalJsonHash(payload.toCanonicalMap()),
      trendBuckets: _buildTrendBuckets(inPeriod, period),
      transfers: transfers,
    );
  }

  static (DateTime, DateTime, DateTime, DateTime, String) _periodBounds(
    DateTime month,
    AiPeriodType period,
  ) {
    if (period == AiPeriodType.weekly) {
      final end = DateTime(month.year, month.month, 22, 23, 59, 59);
      final start = end.subtract(const Duration(days: 6));
      final prevEnd = start.subtract(const Duration(seconds: 1));
      final prevStart = prevEnd.subtract(const Duration(days: 6));
      return (start, end, prevStart, prevEnd, '${month.year}-W51');
    }
    if (period == AiPeriodType.yearly) {
      return (
        DateTime(month.year, 1, 1),
        DateTime(month.year, 12, 31, 23, 59, 59),
        DateTime(month.year - 1, 1, 1),
        DateTime(month.year - 1, 12, 31, 23, 59, 59),
        '${month.year}',
      );
    }
    final mStr = month.month.toString().padLeft(2, '0');
    return (
      DateTime(month.year, month.month, 1),
      DateTime(month.year, month.month + 1, 0, 23, 59, 59),
      DateTime(month.year, month.month - 1, 1),
      DateTime(month.year, month.month, 0, 23, 59, 59),
      '${month.year}-$mStr',
    );
  }

  static List<TrendBucket> _buildTrendBuckets(
    List<TransactionModel> txs,
    AiPeriodType period,
  ) {
    if (period == AiPeriodType.yearly) {
      const labels = <String>['Q1', 'Q2', 'Q3', 'Q4'];
      return List<TrendBucket>.generate(4, (q) {
        return _bucket(labels[q], txs.where((t) => ((t.occurredAt.month - 1) ~/ 3) == q));
      });
    }
    if (period == AiPeriodType.weekly) {
      const labels = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return List<TrendBucket>.generate(7, (d) {
        return _bucket(labels[d], txs.where((t) => t.occurredAt.weekday == d + 1));
      });
    }
    const labels = <String>['Wk 1', 'Wk 2', 'Wk 3', 'Wk 4'];
    return List<TrendBucket>.generate(4, (w) {
      return _bucket(labels[w], txs.where((t) => ((t.occurredAt.day - 1) ~/ 7).clamp(0, 3) == w));
    });
  }

  static TrendBucket _bucket(String label, Iterable<TransactionModel> txs) {
    var exp = 0;
    var inc = 0;
    for (final t in txs) {
      if (t.type == TransactionType.expense) exp += t.amountIdr ?? 0;
      if (t.type == TransactionType.income) inc += t.amountIdr ?? 0;
    }
    return TrendBucket(label: label, expenseIdr: exp, incomeIdr: inc);
  }
}
