import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/stubs/stub_datastore.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/repositories/analytics_export_repository.dart';

/// Stub `CsvExportRepository` (15-column `confirmed` only, SAF & Share Sheet).
final class StubCsvExportRepository implements CsvExportRepository {
  StubCsvExportRepository(this._store);

  final StubDatastore _store;

  @override
  Future<ApiResult<List<CsvExportLogModel>>> fetchLogs() async {
    return ApiResult.ok(List<CsvExportLogModel>.of(_store.csvLogs));
  }

  @override
  Future<ApiResult<CsvOutdatedStatus>> checkOutdatedStatus() async {
    final confirmedCount = _store.transactions
        .where((t) => t.status == TransactionStatus.confirmed)
        .length;
    final lastLog = _store.csvLogs.isNotEmpty ? _store.csvLogs.first : null;
    final lastMutated = _store.settings.lastConfirmedLedgerMutatedAt;
    final isOutdated = lastLog == null ||
        (lastMutated != null && lastMutated.isAfter(lastLog.exportedAt)) ||
        confirmedCount != lastLog.rowCount;
    final hasYearly2026 = _store.csvLogs.any(
      (l) => l.exportScope == CsvExportScope.yearlyArchive && l.targetYear == 2026,
    );
    return ApiResult.ok(
      CsvOutdatedStatus(
        isOutdated: isOutdated,
        hasYearlyReminder: !hasYearly2026,
        currentConfirmedRowCount: confirmedCount,
        lastLog: lastLog,
      ),
    );
  }

  @override
  Future<ApiResult<CsvExportLogModel>> exportCsv({
    required CsvExportScope scope,
    required CsvDeliveryMethod deliveryMethod,
    int? targetYear,
    required DateTime periodStart,
    required DateTime periodEnd,
  }) async {
    final rows = _store.transactions.where((t) {
      if (t.status != TransactionStatus.confirmed) return false;
      if (scope == CsvExportScope.all) return true;
      return !t.occurredAt.isBefore(periodStart) && !t.occurredAt.isAfter(periodEnd);
    }).toList();

    final suffix = switch (scope) {
      CsvExportScope.yearlyArchive => 'archive_${targetYear ?? periodStart.year}',
      CsvExportScope.manualRange =>
        '${periodStart.year}_${periodStart.month.toString().padLeft(2, '0')}',
      CsvExportScope.all => 'all_history',
    };
    final fileName = 'noe_$suffix.csv';
    final fileUri = deliveryMethod == CsvDeliveryMethod.saf
        ? 'content://downloads/Noe/$fileName'
        : null;

    final log = CsvExportLogModel(
      id: _store.nextId('csv'),
      exportScope: scope,
      deliveryMethod: deliveryMethod,
      targetYear: targetYear,
      periodStart: periodStart,
      periodEnd: periodEnd,
      rowCount: rows.length,
      fileName: fileName,
      fileUri: fileUri,
      exportedAt: DateTime.now(),
    );
    _store.csvLogs.insert(0, log);
    final via = deliveryMethod == CsvDeliveryMethod.saf
        ? 'SAF (Downloads/Noe/)'
        : 'Share Sheet / Quick Share';
    return ApiResult.ok(
      log,
      message: '$fileName (${rows.length} confirmed rows) exported via $via.',
    );
  }
}

/// Stub `NativeBridgeRepository` matching 10 MethodChannel methods + EventChannel.
final class StubNativeBridgeRepository implements NativeBridgeRepository {
  StubNativeBridgeRepository(this._store);

  final StubDatastore _store;

  @override
  Future<ApiResult<List<StagingNotificationModel>>> getPendingStaging({int limit = 100}) async {
    return ApiResult.ok(const <StagingNotificationModel>[]);
  }

  @override
  Future<ApiResult<int>> ackDrained(List<int> ids, {int purgeDays = 7}) async {
    return ApiResult.ok(ids.length);
  }

  @override
  Future<ApiResult<List<StagingNotificationModel>>> getFailedStaging({int limit = 100}) async {
    final items = _store.failedStaging
        .where((f) => f.parseStatus == StagingParseStatus.parseFailed)
        .toList()
      ..sort((a, b) => b.postedAt.compareTo(a.postedAt));
    return ApiResult.ok(items.take(limit).toList());
  }

  @override
  Future<ApiResult<bool>> resolveFailedStaging(int stagingId, {int purgeDays = 7}) async {
    final idx = _store.failedStaging.indexWhere((f) => f.id == stagingId);
    if (idx < 0) {
      return ApiResult.fail(message: 'Staging item not found.', code: 'STAGING_NOT_FOUND');
    }
    _store.failedStaging.removeAt(idx);
    return ApiResult.ok(true, message: 'Failed parse item marked as resolved_manual.');
  }

  @override
  Future<ApiResult<bool>> dismissFailedStaging(int stagingId, {int purgeDays = 7}) async {
    final idx = _store.failedStaging.indexWhere((f) => f.id == stagingId);
    if (idx < 0) {
      return ApiResult.fail(message: 'Staging item not found.', code: 'STAGING_NOT_FOUND');
    }
    _store.failedStaging.removeAt(idx);
    return ApiResult.ok(true, message: 'Failed parse notification dismissed.');
  }

  @override
  Future<ApiResult<ListenerHealthModel>> getListenerHealth() async {
    return ApiResult.ok(_store.listenerHealth);
  }

  @override
  Future<ApiResult<bool>> openSystemSettings(String target) async {
    return ApiResult.ok(true, message: 'Opening Android settings ($target).');
  }

  @override
  Future<ApiResult<LaunchIntentModel>> consumeLaunchIntent() async {
    final intent = _store.pendingLaunchIntent;
    _store.pendingLaunchIntent = const LaunchIntentModel();
    return ApiResult.ok(intent);
  }

  @override
  Stream<StagingStreamEvent> watchStagingEvents() => _store.eventController.stream;
}
