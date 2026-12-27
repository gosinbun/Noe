import 'package:noe/core/config/app_env.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/core/utils/hash_utils.dart';
import 'package:noe/data/stubs/stub_datastore.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/repositories/analytics_export_repository.dart';

/// Stub `AiSummaryRepository` with canonical anonymized payload & SHA-256 cache.
final class StubAiSummaryRepository implements AiSummaryRepository {
  StubAiSummaryRepository(this._store);

  final StubDatastore _store;

  @override
  Future<ApiResult<AiSummaryModel?>> getCachedSummary({
    required AiPeriodType periodType,
    required String payloadHash,
  }) async {
    return ApiResult.ok(_store.aiCache['${periodType.name}:$payloadHash']);
  }

  @override
  Future<ApiResult<AiSummaryModel>> generateSummary({
    required AnonymizedSummaryPayload payload,
    required DateTime periodStart,
    required DateTime periodEnd,
    bool simulateRateLimit = false,
  }) async {
    final hash = HashUtils.canonicalJsonHash(payload.toCanonicalMap());
    final cacheKey = '${payload.periodType.name}:$hash';

    if (!simulateRateLimit) {
      final cached = _store.aiCache[cacheKey];
      if (cached != null) {
        return ApiResult.ok(
          cached,
          message: 'Loaded from local cache — 0 Gemini Free Tier quota used.',
        );
      }
    }

    if ((_store.storedGeminiApiKey ?? '').isEmpty) {
      return ApiResult.fail(
        message: 'Gemini API Key is not configured in Android Keystore.',
        code: 'GEMINI_KEY_MISSING',
        detail: 'Open Settings → Security & AI to store your Google AI Studio key.',
      );
    }

    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (simulateRateLimit) {
      return ApiResult.fail(
        message: 'Google AI Studio Free Tier temporary quota reached.',
        code: 'GEMINI_RATE_LIMIT_429',
        detail: 'Noe stays 100% functional offline. Try again in 60 seconds or read cached summary.',
      );
    }

    final sortedCats = payload.expenseByCategoryIdr.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topName = sortedCats.isNotEmpty ? sortedCats.first.key : 'Other';
    final topVal = sortedCats.isNotEmpty ? sortedCats.first.value : 0;
    final saveRate = payload.incomeIdr > 0
        ? (((payload.incomeIdr - payload.expenseIdr) / payload.incomeIdr) * 100).round()
        : 0;
    final changeText = payload.expenseChangePctVsPrevPeriod == null
        ? 'No previous period baseline yet.'
        : 'Spending changed ${payload.expenseChangePctVsPrevPeriod}% vs previous period.';

    final markdown = '''
Smart Summary (${payload.period})
• Top Category: $topName at ${CurrencyFormatter.formatIdr(topVal)} out of ${CurrencyFormatter.formatIdr(payload.expenseIdr)} total (${payload.expenseTransactionCount} expenses).
• Cashflow Health: Net cashflow ${CurrencyFormatter.formatNetIdr(payload.netCashflowIdr)} (~$saveRate% savings rate). $changeText
• Separate Transfers: ${CurrencyFormatter.formatIdr(payload.internalTransfersExcludedIdr)} tracked cleanly as internal transfers without inflating spending.
''';

    final model = AiSummaryModel(
      id: _store.nextId('ai'),
      periodType: payload.periodType,
      periodStart: periodStart,
      periodEnd: periodEnd,
      anonymizedPayloadHash: hash,
      summaryMarkdown: markdown.trim(),
      modelName: AppEnv.geminiModelId,
      tokenUsageEstimate: 365,
      generatedAt: DateTime.now(),
    );
    _store.aiCache[cacheKey] = model;
    return ApiResult.ok(model, message: 'Gemini AI summary generated & cached locally.');
  }
}
