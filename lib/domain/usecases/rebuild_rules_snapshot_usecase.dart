import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/bridge/native_bridge_datasource.dart';
import 'package:noe/data/database/mappers/db_mappers.dart';
import 'package:noe/data/database/noe_database.dart';

/// Builds `rules_snapshot.json` (`SCHEMA.md §2.2`) from `noe_main.db` and writes it
/// atomically via `MethodChannel("syncRulesSnapshot")`.
final class RebuildRulesSnapshotUseCase {
  RebuildRulesSnapshotUseCase(this._db, this._bridge);

  final NoeDatabase _db;
  final NativeBridgeDatasource _bridge;
  int _version = 1;

  Future<ApiResult<int>> execute() async {
    try {
      final jsonStr = await buildSnapshotJson();
      final res = await _bridge.invokeEnvelope(
        'syncRulesSnapshot',
        <String, Object?>{'snapshotJson': jsonStr},
      );
      if (!res.success) {
        return ApiResult.fail(
          message: res.message,
          code: res.primaryErrorCode,
        );
      }
      final bytes = (res.data?['bytes'] as num?)?.toInt() ?? jsonStr.length;
      return ApiResult.ok(bytes, message: 'Rules snapshot synced to Kotlin.');
    } catch (_) {
      return ApiResult.fail(
        message: 'Failed to rebuild Kotlin rules snapshot.',
        code: 'SNAPSHOT_BUILD_ERROR',
      );
    }
  }

  Future<String> buildSnapshotJson() async {
    final settingsRows = await _db.select(_db.appSettingsTable).get();
    final settingsMap = <String, String>{
      for (final r in settingsRows) r.key: r.value,
    };
    final threshold =
        int.tryParse(settingsMap['large_amount_threshold_idr'] ?? '') ?? 500000;
    final globalAliases = _decodeStringList(
      settingsMap['global_owner_aliases_json'],
    );

    final sources = await (_db.select(_db.notificationSourcesTable)
          ..where((t) => t.isEnabled.equals(true)))
        .get();
    final allAccounts = await (_db.select(_db.accountsTable)
          ..where((t) => t.isArchived.equals(false)))
        .get();
    final activeRules = await (_db.select(_db.parserRulesTable)
          ..where((t) => t.isActive.equals(true))
          ..orderBy(<OrderingTerm Function(ParserRulesTable)>[
            (t) => OrderingTerm.asc(t.priority),
          ]))
        .get();

    final enabledSources = <Map<String, Object?>>[];
    for (final src in sources) {
      final groupAccs = allAccounts
          .where((a) => a.accountGroupId == src.accountGroupId)
          .toList();
      final defaultAcc = groupAccs
          .where((a) => a.id == src.defaultAccountId)
          .firstOrNull;
      final subAccs = groupAccs
          .where((a) => a.id != src.defaultAccountId)
          .map(
            (a) => <String, Object?>{
              'account_id': a.id,
              'sub_account_aliases': NoeDbMappers.splitCsvList(
                a.subAccountAliases,
              ),
              'owner_aliases': NoeDbMappers.splitCsvList(a.ownerAliases),
            },
          )
          .toList();
      final srcRules = activeRules
          .where((r) => r.sourceId == src.id)
          .map(
            (r) => <String, Object?>{
              'rule_id': r.id,
              'direction': r.direction,
              'priority': r.priority,
              'target_account_id': r.targetAccountId,
              'match_title_pattern': r.matchTitlePattern,
              'match_body_pattern': r.matchBodyPattern,
              'amount_regex': r.amountRegex,
              'currency_regex': r.currencyRegex,
              'merchant_regex': r.merchantRegex,
              'pocket_regex': r.pocketRegex,
            },
          )
          .toList();

      enabledSources.add(<String, Object?>{
        'source_id': src.id,
        'package_name': src.packageName,
        'app_label': src.appLabel,
        'default_account_id': src.defaultAccountId,
        'default_account_owner_aliases': NoeDbMappers.splitCsvList(
          defaultAcc?.ownerAliases ?? '',
        ),
        'sub_accounts': subAccs,
        'rules': srcRules,
      });
    }

    _version += 1;
    return jsonEncode(<String, Object?>{
      'version': _version,
      'generated_at': DateTime.now().millisecondsSinceEpoch,
      'large_amount_threshold_idr': threshold,
      'global_owner_aliases': globalAliases,
      'enabled_sources': enabledSources,
    });
  }

  List<String> _decodeStringList(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const <String>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List<Object?>) {
        return decoded
            .whereType<String>()
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
    } catch (_) {
      // Fallback safely on malformed JSON
    }
    return const <String>[];
  }
}
