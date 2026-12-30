import 'package:drift/drift.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/database/mappers/db_mappers.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/repositories/analytics_export_repository.dart';
import 'package:noe/domain/usecases/export_csv_usecase.dart';

/// Production `CsvExportRepository` backed by `ExportCsvUseCase` (SAF + Share Sheet).
final class DriftCsvExportRepository implements CsvExportRepository {
  const DriftCsvExportRepository(this._db, this._useCase);

  final NoeDatabase _db;
  final ExportCsvUseCase _useCase;

  @override
  Future<ApiResult<List<CsvExportLogModel>>> fetchLogs() async {
    try {
      final rows = await (_db.select(_db.csvExportLogsTable)
            ..orderBy(<OrderingTerm Function(CsvExportLogsTable)>[
              (t) => OrderingTerm.desc(t.exportedAt),
            ]))
          .get();
      return ApiResult.ok(rows.map(NoeDbMappers.toCsvLog).toList());
    } catch (_) {
      return ApiResult.fail(
        message: 'Failed to load CSV export history.',
        code: 'DB_READ_ERROR',
      );
    }
  }

  @override
  Future<ApiResult<CsvOutdatedStatus>> checkOutdatedStatus() =>
      _useCase.checkOutdatedStatus();

  @override
  Future<ApiResult<CsvExportLogModel>> exportCsv({
    required CsvExportScope scope,
    required CsvDeliveryMethod deliveryMethod,
    int? targetYear,
    required DateTime periodStart,
    required DateTime periodEnd,
  }) async {
    final res = await _useCase.buildAndExport(
      scope: scope,
      deliveryMethod: deliveryMethod,
      targetYear: targetYear,
      periodStart: periodStart,
      periodEnd: periodEnd,
    );
    final data = res.data;
    if (!res.success || data == null) {
      return ApiResult.fail(message: res.message, code: res.primaryErrorCode);
    }
    return ApiResult.ok(data.log, message: res.message);
  }
}
