import 'dart:io';

import 'package:drift/drift.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/bridge/native_bridge_datasource.dart';
import 'package:noe/data/database/mappers/db_mappers.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/usecases/csv_rfc4180_formatter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

typedef ShareCsvFileHandler = Future<void> Function(File file, String fileName);

/// Orchestrates 15-column confirmed-only CSV export (SAF & Share Sheet) & outdated check.
final class ExportCsvUseCase {
  ExportCsvUseCase({
    required this.db,
    required this.bridge,
    ShareCsvFileHandler? shareHandler,
    Future<Directory> Function()? tempDirProvider,
  }) : _shareHandler = shareHandler ?? _defaultShareHandler,
       _tempDirProvider = tempDirProvider ?? getTemporaryDirectory;

  final NoeDatabase db;
  final NativeBridgeDatasource bridge;
  final ShareCsvFileHandler _shareHandler;
  final Future<Directory> Function() _tempDirProvider;

  Future<ApiResult<CsvOutdatedStatus>> checkOutdatedStatus() async {
    try {
      final confirmedRows = await (db.select(db.transactionsTable)
            ..where((t) => t.status.equals('confirmed')))
          .get();
      final logs = await (db.select(db.csvExportLogsTable)
            ..orderBy(<OrderingTerm Function(CsvExportLogsTable)>[
              (t) => OrderingTerm.desc(t.exportedAt),
            ]))
          .get();
      final mutatedRow = await (db.select(db.appSettingsTable)
            ..where((t) => t.key.equals('last_confirmed_ledger_mutated_at')))
          .getSingleOrNull();

      final lastLog = logs.isNotEmpty ? NoeDbMappers.toCsvLog(logs.first) : null;
      final mutatedMs = int.tryParse(mutatedRow?.value ?? '');
      final lastMutated = mutatedMs != null
          ? DateTime.fromMillisecondsSinceEpoch(mutatedMs)
          : null;
      final scopeCount = lastLog == null
          ? confirmedRows.length
          : _countConfirmedInLogScope(confirmedRows, lastLog);
      final isOutdated = lastLog == null ||
          (lastMutated != null && lastMutated.isAfter(lastLog.exportedAt)) ||
          scopeCount != lastLog.rowCount;
      final prevYear = DateTime.now().year - 1;
      final hasPrevYearTx = confirmedRows.any(
        (t) => DateTime.fromMillisecondsSinceEpoch(t.occurredAt).year == prevYear,
      );
      final hasPrevYearLog = logs.any(
        (l) => l.exportScope == 'yearly_archive' && l.targetYear == prevYear,
      );

      return ApiResult.ok(
        CsvOutdatedStatus(
          isOutdated: isOutdated,
          hasYearlyReminder: hasPrevYearTx && !hasPrevYearLog,
          currentConfirmedRowCount: confirmedRows.length,
          lastLog: lastLog,
        ),
      );
    } catch (_) {
      return ApiResult.fail(
        message: 'Failed to inspect CSV archive status.',
        code: 'CSV_STATUS_ERROR',
      );
    }
  }

  Future<ApiResult<({CsvExportLogModel log, String csvContent})>> buildAndExport({
    required CsvExportScope scope,
    required CsvDeliveryMethod deliveryMethod,
    int? targetYear,
    required DateTime periodStart,
    required DateTime periodEnd,
  }) async {
    try {
      final csv = await CsvRfc4180Formatter.buildFromDatabase(
        db: db,
        scope: scope,
        periodStart: periodStart,
        periodEnd: periodEnd,
      );
      final fileName = CsvRfc4180Formatter.fileNameFor(scope, targetYear, periodStart);
      String? fileUri;

      if (deliveryMethod == CsvDeliveryMethod.saf) {
        final safRes = await bridge.invokeEnvelope(
          'saveCsvWithSaf',
          <String, Object?>{'fileName': fileName, 'csvContent': csv.content},
        );
        if (!safRes.success) {
          return ApiResult.fail(
            message: safRes.message,
            code: safRes.primaryErrorCode,
          );
        }
        fileUri = safRes.data?['fileUri'] as String?;
      } else {
        final tempDir = await _tempDirProvider();
        final tempFile = File(p.join(tempDir.path, fileName));
        try {
          await tempFile.writeAsString(csv.content, flush: true);
          await _shareHandler(tempFile, fileName);
        } finally {
          if (await tempFile.exists()) await tempFile.delete();
        }
        fileUri = null;
      }

      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final id = 'csv_$nowMs';
      await db.into(db.csvExportLogsTable).insert(
        CsvExportLogsTableCompanion.insert(
          id: id,
          exportScope: NoeDbMappers.csvScopeDb(scope),
          deliveryMethod: NoeDbMappers.csvDeliveryDb(deliveryMethod),
          targetYear: Value<int?>(targetYear),
          periodStart: periodStart.millisecondsSinceEpoch,
          periodEnd: periodEnd.millisecondsSinceEpoch,
          rowCount: csv.rowCount,
          fileName: fileName,
          fileUri: Value<String?>(fileUri),
          exportedAt: nowMs,
        ),
      );
      final log = CsvExportLogModel(
        id: id,
        exportScope: scope,
        deliveryMethod: deliveryMethod,
        targetYear: targetYear,
        periodStart: periodStart,
        periodEnd: periodEnd,
        rowCount: csv.rowCount,
        fileName: fileName,
        fileUri: fileUri,
        exportedAt: DateTime.fromMillisecondsSinceEpoch(nowMs),
      );
      final via = deliveryMethod == CsvDeliveryMethod.saf
          ? 'Android SAF'
          : 'Share Sheet';
      return ApiResult.ok(
        (log: log, csvContent: csv.content),
        message: '$fileName (${csv.rowCount} confirmed rows) exported via $via.',
      );
    } catch (_) {
      return ApiResult.fail(
        message: 'Failed to export CSV archive.',
        code: 'CSV_EXPORT_ERROR',
      );
    }
  }

  int _countConfirmedInLogScope(List<TransactionRow> rows, CsvExportLogModel log) {
    if (log.exportScope == CsvExportScope.all) return rows.length;
    final startMs = log.periodStart.millisecondsSinceEpoch;
    final endMs = log.periodEnd.millisecondsSinceEpoch;
    return rows.where((r) => r.occurredAt >= startMs && r.occurredAt <= endMs).length;
  }

  static Future<void> _defaultShareHandler(File file, String fileName) async {
    await SharePlus.instance.share(
      ShareParams(
        files: <XFile>[XFile(file.path, mimeType: 'text/csv', name: fileName)],
        subject: 'Noe Finance CSV Archive ($fileName)',
      ),
    );
  }
}
