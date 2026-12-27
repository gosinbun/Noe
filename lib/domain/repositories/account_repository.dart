import 'package:noe/core/state/api_result.dart';
import 'package:noe/domain/entities/account_models.dart';

/// Kontrak repositori 11 grup institusi (`account_groups`) & Kantong/Sub-Akun (`accounts`).
abstract interface class AccountRepository {
  Future<ApiResult<List<AccountGroupModel>>> fetchAccountGroups();

  Future<ApiResult<List<AccountModel>>> fetchAccounts({
    bool includeArchived = false,
  });

  Future<ApiResult<AccountModel>> createAccount({
    required String accountGroupId,
    required String name,
    required List<String> subAccountAliases,
    required List<String> ownerAliases,
  });

  Future<ApiResult<AccountModel>> updateAccount({
    required String accountId,
    required String name,
    required List<String> subAccountAliases,
    required List<String> ownerAliases,
  });

  Future<ApiResult<void>> archiveAccount(String accountId);
}
