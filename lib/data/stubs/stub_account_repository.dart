import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/stubs/stub_datastore.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/repositories/account_repository.dart';

/// Stub `AccountRepository` for 11 independent institutions & pockets (soft-delete).
final class StubAccountRepository implements AccountRepository {
  StubAccountRepository(this._store);

  final StubDatastore _store;

  @override
  Future<ApiResult<List<AccountGroupModel>>> fetchAccountGroups() async {
    final active = _store.accountGroups.where((g) => !g.isArchived).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return ApiResult.ok(active);
  }

  @override
  Future<ApiResult<List<AccountModel>>> fetchAccounts({
    bool includeArchived = false,
  }) async {
    final list = _store.accounts
        .where((a) => includeArchived || !a.isArchived)
        .toList();
    return ApiResult.ok(list);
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
    final now = DateTime.now();
    final created = AccountModel(
      id: _store.nextId('acc'),
      accountGroupId: accountGroupId,
      name: trimmed,
      subAccountAliases: subAccountAliases,
      ownerAliases: ownerAliases,
      isDefaultInGroup: false,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );
    _store.accounts.add(created);
    return ApiResult.ok(created, message: 'Pocket "$trimmed" added.');
  }

  @override
  Future<ApiResult<AccountModel>> updateAccount({
    required String accountId,
    required String name,
    required List<String> subAccountAliases,
    required List<String> ownerAliases,
  }) async {
    final idx = _store.accounts.indexWhere((a) => a.id == accountId);
    if (idx < 0) {
      return ApiResult.fail(message: 'Account not found.', code: 'ACCOUNT_NOT_FOUND');
    }
    final updated = _store.accounts[idx].copyWith(
      name: name.trim(),
      subAccountAliases: subAccountAliases,
      ownerAliases: ownerAliases,
      updatedAt: DateTime.now(),
    );
    _store.accounts[idx] = updated;
    return ApiResult.ok(updated, message: 'Pocket updated.');
  }

  @override
  Future<ApiResult<void>> archiveAccount(String accountId) async {
    final idx = _store.accounts.indexWhere((a) => a.id == accountId);
    if (idx < 0) {
      return ApiResult.fail(message: 'Account not found.', code: 'ACCOUNT_NOT_FOUND');
    }
    final acc = _store.accounts[idx];
    final isSourceDefault = _store.sources.any((s) => s.defaultAccountId == acc.id);
    if (acc.isDefaultInGroup || isSourceDefault) {
      return ApiResult.fail(
        message: 'Default institution account cannot be archived.',
        code: 'DEFAULT_ACCOUNT_PROTECTED',
      );
    }
    _store.accounts[idx] = acc.copyWith(isArchived: true, updatedAt: DateTime.now());
    return ApiResult.ok(null, message: 'Pocket archived (history preserved).');
  }
}
