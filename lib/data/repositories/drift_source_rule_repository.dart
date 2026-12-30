import 'package:drift/drift.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/database/mappers/db_mappers.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/domain/repositories/settings_and_rules_repository.dart';
import 'package:noe/domain/usecases/rebuild_rules_snapshot_usecase.dart';
import 'package:noe/domain/usecases/test_parser_rule_usecase.dart';

/// Production Drift `SourceRuleRepository` with regex validation & atomic snapshot sync.
final class DriftSourceRuleRepository implements SourceRuleRepository {
  const DriftSourceRuleRepository(this._db, this._rebuildSnapshot);

  final NoeDatabase _db;
  final RebuildRulesSnapshotUseCase _rebuildSnapshot;
  static const TestParserRuleUseCase _validator = TestParserRuleUseCase();

  @override
  Future<ApiResult<List<NotificationSourceModel>>> fetchSources() async {
    try {
      final rows = await _db.select(_db.notificationSourcesTable).get();
      return ApiResult.ok(rows.map(NoeDbMappers.toSource).toList());
    } catch (_) {
      return ApiResult.fail(message: 'Failed to load sources.', code: 'DB_READ_ERROR');
    }
  }

  @override
  Future<ApiResult<NotificationSourceModel>> toggleSource({
    required String sourceId,
    required bool isEnabled,
  }) async {
    try {
      final existing = await (_db.select(_db.notificationSourcesTable)
            ..where((t) => t.id.equals(sourceId)))
          .getSingleOrNull();
      if (existing == null) {
        return ApiResult.fail(message: 'Source not found.', code: 'SOURCE_NOT_FOUND');
      }
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      await (_db.update(_db.notificationSourcesTable)..where((t) => t.id.equals(sourceId)))
          .write(
            NotificationSourcesTableCompanion(
              isEnabled: Value<bool>(isEnabled),
              updatedAt: Value<int>(nowMs),
            ),
          );
      await _rebuildSnapshot.execute();
      final updated = NoeDbMappers.toSource(existing).copyWith(
        isEnabled: isEnabled,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(nowMs),
      );
      return ApiResult.ok(
        updated,
        message: '${updated.appLabel} ${isEnabled ? 'enabled' : 'disabled'} • snapshot synced.',
      );
    } catch (_) {
      return ApiResult.fail(message: 'Failed to update source.', code: 'DB_WRITE_ERROR');
    }
  }

  @override
  Future<ApiResult<List<ParserRuleModel>>> fetchParserRules() async {
    try {
      final rows = await (_db.select(_db.parserRulesTable)
            ..orderBy(<OrderingTerm Function(ParserRulesTable)>[
              (t) => OrderingTerm.asc(t.priority),
            ]))
          .get();
      return ApiResult.ok(rows.map(NoeDbMappers.toParserRule).toList());
    } catch (_) {
      return ApiResult.fail(message: 'Failed to load parser rules.', code: 'DB_READ_ERROR');
    }
  }

  @override
  Future<ApiResult<ParserRuleModel>> saveParserRule(ParserRuleModel rule) async {
    if (rule.ruleName.trim().length < 2) {
      return ApiResult.fail(
        message: 'Rule name must be at least 2 characters.',
        code: 'INVALID_RULE_NAME',
      );
    }
    if (rule.matchBodyPattern.trim().isEmpty) {
      return ApiResult.fail(
        message: 'Match Body Pattern is required.',
        code: 'EMPTY_BODY_PATTERN',
      );
    }
    for (final p in <String?>[
      rule.matchTitlePattern,
      rule.matchBodyPattern,
      rule.amountRegex,
      rule.currencyRegex,
      rule.merchantRegex,
      rule.pocketRegex,
    ]) {
      final err = _validator.validatePattern(p);
      if (err != null) return ApiResult.fail(message: err, code: 'INVALID_REGEX');
    }

    try {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final id = rule.id.isEmpty ? 'rule_$nowMs' : rule.id;
      await _db.into(_db.parserRulesTable).insertOnConflictUpdate(
        ParserRulesTableCompanion.insert(
          id: id,
          sourceId: rule.sourceId,
          targetAccountId: Value<String?>(rule.targetAccountId),
          ruleName: rule.ruleName.trim(),
          direction: NoeDbMappers.ruleDirectionDb(rule.direction),
          matchTitlePattern: Value<String?>(rule.matchTitlePattern),
          matchBodyPattern: rule.matchBodyPattern.trim(),
          amountRegex: Value<String?>(rule.amountRegex),
          currencyRegex: Value<String?>(rule.currencyRegex),
          merchantRegex: Value<String?>(rule.merchantRegex),
          pocketRegex: Value<String?>(rule.pocketRegex),
          priority: Value<int>(rule.priority),
          isActive: Value<bool>(rule.isActive),
          isCustom: Value<bool>(rule.id.isEmpty ? true : rule.isCustom),
          updatedAt: nowMs,
        ),
      );
      await _rebuildSnapshot.execute();
      final saved = await (_db.select(_db.parserRulesTable)..where((t) => t.id.equals(id)))
          .getSingle();
      return ApiResult.ok(
        NoeDbMappers.toParserRule(saved),
        message: 'Parser rule saved & Kotlin snapshot synced.',
      );
    } catch (_) {
      return ApiResult.fail(message: 'Failed to save parser rule.', code: 'DB_WRITE_ERROR');
    }
  }

  @override
  Future<ApiResult<void>> deleteParserRule(String ruleId) async {
    try {
      await (_db.delete(_db.parserRulesTable)..where((t) => t.id.equals(ruleId))).go();
      await _rebuildSnapshot.execute();
      return ApiResult.ok(null, message: 'Parser rule deleted & snapshot synced.');
    } catch (_) {
      return ApiResult.fail(message: 'Failed to delete parser rule.', code: 'DB_WRITE_ERROR');
    }
  }
}
