import 'package:drift/drift.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/core/utils/hash_utils.dart';
import 'package:noe/data/database/mappers/db_mappers.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/data/remote/gemini_api_client.dart';
import 'package:noe/data/security/keystore_service.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';

/// Deterministic anonymized Gemini AI Summarizer use case (`ARCHITECTURE.md §4.2`).
/// Checks local `ai_summaries` SHA-256 cache before calling Gemini Free Tier API.
final class GenerateAiSummaryUseCase {
  const GenerateAiSummaryUseCase({
    required this.db,
    required this.keystore,
    required this.client,
  });

  final NoeDatabase db;
  final KeystoreService keystore;
  final GeminiApiClient client;

  Future<ApiResult<AiSummaryModel?>> getCached({
    required AiPeriodType periodType,
    required String payloadHash,
  }) async {
    try {
      final row = await (db.select(db.aiSummariesTable)
            ..where(
              (t) =>
                  t.periodType.equals(periodType.name) &
                  t.anonymizedPayloadHash.equals(payloadHash),
            )
            ..orderBy(<OrderingTerm Function(AiSummariesTable)>[
              (t) => OrderingTerm.desc(t.generatedAt),
            ])
            ..limit(1))
          .getSingleOrNull();
      return ApiResult.ok(row == null ? null : NoeDbMappers.toAiSummary(row));
    } catch (_) {
      return ApiResult.fail(
        message: 'Failed to read local AI summary cache.',
        code: 'AI_CACHE_READ_ERROR',
      );
    }
  }

  Future<ApiResult<AiSummaryModel>> execute({
    required AnonymizedSummaryPayload payload,
    required DateTime periodStart,
    required DateTime periodEnd,
    bool simulateRateLimit = false,
  }) async {
    final hash = HashUtils.canonicalJsonHash(payload.toCanonicalMap());
    if (!simulateRateLimit) {
      final cached = await getCached(
        periodType: payload.periodType,
        payloadHash: hash,
      );
      final hit = cached.data;
      if (hit != null) {
        return ApiResult.ok(
          hit,
          message: 'Loaded from local cache — 0 Gemini Free Tier quota used.',
        );
      }
    }

    if (simulateRateLimit) {
      return ApiResult.fail(
        message: 'Google AI Studio Free Tier temporary quota reached.',
        code: 'GEMINI_RATE_LIMIT_429',
        detail: 'Noe stays 100% functional offline. Try again in 60 seconds or read cached summary.',
      );
    }

    final apiKey = await keystore.readGeminiApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      return ApiResult.fail(
        message: 'Gemini API Key is not configured in Android Keystore.',
        code: 'GEMINI_KEY_MISSING',
        detail: 'Open Settings → Security & AI to store your Google AI Studio key.',
      );
    }

    final res = await client.generateFromAnonymizedPayload(
      payload: payload,
      apiKey: apiKey,
    );
    final data = res.data;
    if (!res.success || data == null) {
      return ApiResult.fail(
        message: res.message,
        code: res.primaryErrorCode,
        detail: res.primaryErrorDetail,
      );
    }

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final id = 'ai_${payload.periodType.name}_$nowMs';
    await db.into(db.aiSummariesTable).insertOnConflictUpdate(
      AiSummariesTableCompanion.insert(
        id: id,
        periodType: payload.periodType.name,
        periodStart: periodStart.millisecondsSinceEpoch,
        periodEnd: periodEnd.millisecondsSinceEpoch,
        anonymizedPayloadHash: hash,
        summaryMarkdown: data.summaryMarkdown,
        modelName: data.modelName,
        tokenUsageEstimate: Value<int>(data.tokenUsageEstimate),
        generatedAt: nowMs,
      ),
    );

    return ApiResult.ok(
      AiSummaryModel(
        id: id,
        periodType: payload.periodType,
        periodStart: periodStart,
        periodEnd: periodEnd,
        anonymizedPayloadHash: hash,
        summaryMarkdown: data.summaryMarkdown,
        modelName: data.modelName,
        tokenUsageEstimate: data.tokenUsageEstimate,
        generatedAt: DateTime.fromMillisecondsSinceEpoch(nowMs),
      ),
      message: res.message,
    );
  }
}
