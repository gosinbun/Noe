import 'package:noe/core/state/api_result.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';

/// Kontrak repositori Gemini AI Summarizer (payload anonim + cache `ai_summaries`).
abstract interface class AiSummaryRepository {
  Future<ApiResult<AiSummaryModel?>> getCachedSummary({
    required AiPeriodType periodType,
    required String payloadHash,
  });

  Future<ApiResult<AiSummaryModel>> generateSummary({
    required AnonymizedSummaryPayload payload,
    required DateTime periodStart,
    required DateTime periodEnd,
    bool simulateRateLimit = false,
  });
}

/// Kontrak repositori Arsip CSV 15 kolom (`confirmed` only, SAF & Share Sheet).
abstract interface class CsvExportRepository {
  Future<ApiResult<List<CsvExportLogModel>>> fetchLogs();

  Future<ApiResult<CsvOutdatedStatus>> checkOutdatedStatus();

  Future<ApiResult<CsvExportLogModel>> exportCsv({
    required CsvExportScope scope,
    required CsvDeliveryMethod deliveryMethod,
    int? targetYear,
    required DateTime periodStart,
    required DateTime periodEnd,
  });
}

/// Kontrak lintas-batas Android Native Bridge (`MethodChannel` + `EventChannel`).
abstract interface class NativeBridgeRepository {
  Future<ApiResult<List<StagingNotificationModel>>> getPendingStaging({
    int limit = 100,
  });

  Future<ApiResult<int>> ackDrained(List<int> ids, {int purgeDays = 7});

  Future<ApiResult<List<StagingNotificationModel>>> getFailedStaging({
    int limit = 100,
  });

  Future<ApiResult<bool>> resolveFailedStaging(
    int stagingId, {
    int purgeDays = 7,
  });

  Future<ApiResult<bool>> dismissFailedStaging(
    int stagingId, {
    int purgeDays = 7,
  });

  Future<ApiResult<ListenerHealthModel>> getListenerHealth();

  Future<ApiResult<bool>> openSystemSettings(String target);

  Future<ApiResult<LaunchIntentModel>> consumeLaunchIntent();

  Stream<StagingStreamEvent> watchStagingEvents();
}
