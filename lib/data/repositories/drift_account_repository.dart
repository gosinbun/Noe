import 'package:drift/drift.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/database/mappers/db_mappers.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/repositories/account_repository.dart';
import 'package:noe/domain/usecases/rebuild_rules_snapshot_usecase.dart';

/// Production Drift `AccountRepository` for 11 independent institutions & pockets.
final class DriftAccountRepository implements AccountRepository {
  const DriftAccountRepository(this._db, this._rebuildSnapshot);

  final NoeDatabase _db;
  final RebuildRulesSnapshotUseCase _rebuildSnapshot;

  @override
  Future<ApiResult<List<AccountGroupModel>>> fetchAccountGroups() async {
    try {
      final rows = await (_db.select(_db.accountGroupsTable)
            ..where((t) => t.isArchived.equals(false))
            ..orderBy(<OrderingTerm Function(AccountGroupsTable)>[
              (t) => OrderingTerm.asc(t.sortOrder),
            ]))
          .get();
      return ApiResult.ok(rows.map(NoeDbMappers.toAccountGroup).toList());
    } catch (_) {
      return ApiResult.fail(
        message: 'Failed to load institution groups.',
        code: 'DB_READ_ERROR',
      );
    }
  }

  @override
  Future<ApiResult<List<AccountModel>>> fetchAccounts({
    bool includeArchived = false,
  }) async {
    try {
      final query = _db.select(_db.accountsTable);
      if (!includeArchived) query.where((t) => t.isArchived.equals(false));
      final rows = await query.get();
      return ApiResult.ok(rows.map(NoeDbMappers.toAccount).toList());
    } catch (_) {
      return ApiResult.fail(
        message: 'Failed to load accounts & pockets.',
        code: 'DB_READ_ERROR',
      );
    }
  }

  @override
  Future<ApiResult<AccountModel>> createAccount({
    required String accountGroupId,
    required String name,
    required List<String> subAccountAliases,
    required List<String> ownerAliases,
  }) async {
    final trimmed = name.trim();
    if (trimmed.length < 2) {
      return ApiResult.fail(
        message: 'Pocket name must be at least 2 characters.',
        code: 'INVALID_ACCOUNT_NAME',
      );
    }
    try {
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final id = 'acc_$nowMs';
      await _db.into(_db.accountsTable).insert(
        AccountsTableCompanion.insert(
          id: id,
          accountGroupId: accountGroupId,
          name: trimmed,
          subAccountAliases: Value<String>(subAccountAliases.join(',')),
          ownerAliases: Value<String>(ownerAliases.join(',')),
          isDefaultInGroup: const Value<bool>(false),
          isArchived: const Value<bool>(false),
          createdAt: nowMs,
          updatedAt: nowMs,
        ),
      );
      await _rebuildSnapshot.execute();
      final dt = DateTime.fromMillisecondsSinceEpoch(nowMs);
      return ApiResult.ok(
        AccountModel(
          id: id,
          accountGroupId: accountGroupId,
          name: trimmed,
          subAccountAliases: subAccountAliases,
          ownerAliases: ownerAliases,
          isDefaultInGroup: false,
          isArchived: false,
          createdAt: dt,
          updatedAt: dt,
        ),
        message: 'Pocket "$trimmed" added.',
      );
    } catch (_) {
      return ApiResult.fail(
        message: 'Could not add pocket (name may already exist in this institution).',
        code: 'DB_WRITE_ERROR',
      );
    }
  }

  @override
  Future<ApiResult<AccountModel>> updateAccount({
    required String accountId,
    required String name,
    required List<String> subAccountAliases,
    required List<String> ownerAliases,
  }) async {
    final trimmed = name.trim();
    if (trimmed.length < 2) {
      return ApiResult.fail(
        message: 'Pocket name must be at least 2 characters.',
        code: 'INVALID_ACCOUNT_NAME',
      );
    }
    try {
      final existing = await (_db.select(_db.accountsTable)
            ..where((t) => t.id.equals(accountId)))
          .getSingleOrNull();
      if (existing == null) {
        return ApiResult.fail(
          message: 'Account not found.',
          code: 'ACCOUNT_NOT_FOUND',
        );
      }
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      await (_db.update(_db.accountsTable)..where((t) => t.id.equals(accountId)))
          .write(
            AccountsTableCompanion(
              name: Value<String>(trimmed),
              subAccountAliases: Value<String>(subAccountAliases.join(',')),
              ownerAliases: Value<String>(ownerAliases.join(',')),
              updatedAt: Value<int>(nowMs),
            ),
          );
      await _rebuildSnapshot.execute();
      return ApiResult.ok(
        NoeDbMappers.toAccount(existing).copyWith(
          name: trimmed,
          subAccountAliases: subAccountAliases,
          ownerAliases: ownerAliases,
          updatedAt: DateTime.fromMillisecondsSinceEpoch(nowMs),
        ),
        message: 'Pocket updated.',
      );
    } catch (_) {
      return ApiResult.fail(
        message: 'Failed to update pocket.',
        code: 'DB_WRITE_ERROR',
      );
    }
  }

  @override
  Future<ApiResult<void>> archiveAccount(String accountId) async {
    try {
      final acc = await (_db.select(_db.accountsTable)
            ..where((t) => t.id.equals(accountId)))
          .getSingleOrNull();
      if (acc == null) {
        return ApiResult.fail(
          message: 'Account not found.',
          code: 'ACCOUNT_NOT_FOUND',
        );
      }
      final usedAsDefault = await (_db.select(_db.notificationSourcesTable)
            ..where((t) => t.defaultAccountId.equals(accountId)))
          .get();
      if (acc.isDefaultInGroup || usedAsDefault.isNotEmpty) {
        return ApiResult.fail(
          message: 'Default institution account cannot be archived.',
          code: 'DEFAULT_ACCOUNT_PROTECTED',
        );
      }
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      await (_db.update(_db.accountsTable)..where((t) => t.id.equals(accountId)))
          .write(
            AccountsTableCompanion(
              isArchived: const Value<bool>(true),
              updatedAt: Value<int>(nowMs),
            ),
          );
      await _rebuildSnapshot.execute();
      return ApiResult.ok(null, message: 'Pocket archived (history preserved).');
    } catch (_) {
      return ApiResult.fail(
        message: 'Failed to archive pocket.',
        code: 'DB_WRITE_ERROR',
      );
    }
  }
}
