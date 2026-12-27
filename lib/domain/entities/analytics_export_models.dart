import 'package:noe/domain/entities/noe_enums.dart';

/// Cache ringkasan AI lokal di `ai_summaries` (SCHEMA.md §3.8).
final class AiSummaryModel {
  const AiSummaryModel({
    required this.id,
    required this.periodType,
    required this.periodStart,
    required this.periodEnd,
    required this.anonymizedPayloadHash,
    required this.summaryMarkdown,
    required this.modelName,
    required this.tokenUsageEstimate,
    required this.generatedAt,
  });

  final String id;
  final AiPeriodType periodType;
  final DateTime periodStart;
  final DateTime periodEnd;
  final String anonymizedPayloadHash;
  final String summaryMarkdown;
  final String modelName;
  final int tokenUsageEstimate;
  final DateTime generatedAt;
}

/// Riwayat ekspor CSV (`saf` & `share_sheet`) sesuai SCHEMA.md §3.9.
final class CsvExportLogModel {
  const CsvExportLogModel({
    required this.id,
    required this.exportScope,
    required this.deliveryMethod,
    this.targetYear,
    required this.periodStart,
    required this.periodEnd,
    required this.rowCount,
    required this.fileName,
    this.fileUri,
    required this.exportedAt,
  });

  final String id;
  final CsvExportScope exportScope;
  final CsvDeliveryMethod deliveryMethod;
  final int? targetYear;
  final DateTime periodStart;
  final DateTime periodEnd;
  final int rowCount;
  final String fileName;
  final String? fileUri;
  final DateTime exportedAt;
}

/// Kontrak Kanonis Tunggal yang diizinkan keluar ke Gemini API (nol PII, SCHEMA.md §4.1).
final class AnonymizedSummaryPayload {
  const AnonymizedSummaryPayload({
    required this.period,
    required this.periodType,
    this.currency = 'IDR',
    this.piiIncluded = false,
    required this.expenseIdr,
    required this.incomeIdr,
    required this.netCashflowIdr,
    required this.internalTransfersExcludedIdr,
    required this.expenseTransactionCount,
    this.expenseChangePctVsPrevPeriod,
    required this.expenseByCategoryIdr,
  });

  final String period;
  final AiPeriodType periodType;
  final String currency;
  final bool piiIncluded;
  final int expenseIdr;
  final int incomeIdr;
  final int netCashflowIdr;
  final int internalTransfersExcludedIdr;
  final int expenseTransactionCount;
  final double? expenseChangePctVsPrevPeriod;
  final Map<String, int> expenseByCategoryIdr;

  Map<String, Object?> toCanonicalMap() {
    final sortedCategories = <String, int>{
      for (final key in expenseByCategoryIdr.keys.toList()..sort())
        key: expenseByCategoryIdr[key] ?? 0,
    };
    return <String, Object?>{
      'period': period,
      'period_type': periodType.name,
      'currency': currency,
      'pii_included': piiIncluded,
      'totals': <String, Object?>{
        'expense_idr': expenseIdr,
        'income_idr': incomeIdr,
        'net_cashflow_idr': netCashflowIdr,
        'internal_transfers_excluded_idr': internalTransfersExcludedIdr,
        'expense_transaction_count': expenseTransactionCount,
        'expense_change_pct_vs_prev_period': expenseChangePctVsPrevPeriod,
      },
      'expense_by_category_idr': sortedCategories,
    };
  }
}

/// Ringkasan hasil cek status outdated CSV terhadap ledger `confirmed`.
final class CsvOutdatedStatus {
  const CsvOutdatedStatus({
    required this.isOutdated,
    required this.hasYearlyReminder,
    required this.currentConfirmedRowCount,
    this.lastLog,
  });

  final bool isOutdated;
  final bool hasYearlyReminder;
  final int currentConfirmedRowCount;
  final CsvExportLogModel? lastLog;
}
