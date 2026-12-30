import 'package:noe/core/state/api_result.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/repositories/analytics_export_repository.dart';
import 'package:noe/domain/usecases/generate_ai_summary_usecase.dart';

/// Production `AiSummaryRepository` backed by `ai_summaries` Drift cache & `GeminiApiClient`.
final class DriftAiSummaryRepository implements AiSummaryRepository {
  const DriftAiSummaryRepository(this._useCase);

  final GenerateAiSummaryUseCase _useCase;

  @override
  Future<ApiResult<AiSummaryModel?>> getCachedSummary({
    required AiPeriodType periodType,
    required String payloadHash,
  }) => _useCase.getCached(periodType: periodType, payloadHash: payloadHash);

  @override
  Future<ApiResult<AiSummaryModel>> generateSummary({
    required AnonymizedSummaryPayload payload,
    required DateTime periodStart,
    required DateTime periodEnd,
    bool simulateRateLimit = false,
  }) => _useCase.execute(
    payload: payload,
    periodStart: periodStart,
    periodEnd: periodEnd,
    simulateRateLimit: simulateRateLimit,
  );
}
