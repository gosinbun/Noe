import 'package:noe/core/state/api_result.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';

/// Kontrak repositori kategori (`categories`) dengan proteksi kategori sistem `Lainnya`.
abstract interface class CategoryRepository {
  Future<ApiResult<List<CategoryModel>>> fetchCategories({
    CategoryKind? kind,
    bool includeArchived = false,
  });

  Future<ApiResult<CategoryModel>> saveCategory({
    String? existingId,
    required String name,
    required CategoryKind kind,
    required String iconKey,
    required String colorHex,
  });

  Future<ApiResult<void>> archiveCategory(String categoryId);
}

/// Kontrak repositori sumber notifikasi (`notification_sources`) & parser rules (`parser_rules`).
abstract interface class SourceRuleRepository {
  Future<ApiResult<List<NotificationSourceModel>>> fetchSources();

  Future<ApiResult<NotificationSourceModel>> toggleSource({
    required String sourceId,
    required bool isEnabled,
  });

  Future<ApiResult<List<ParserRuleModel>>> fetchParserRules();

  Future<ApiResult<ParserRuleModel>> saveParserRule(ParserRuleModel rule);

  Future<ApiResult<void>> deleteParserRule(String ruleId);
}

/// Kontrak repositori pengaturan lokal, Keystore Gemini API Key, dan autentikasi biometrik.
abstract interface class SettingsSecurityRepository {
  Future<ApiResult<AppSettingsSnapshot>> fetchSettings();

  Future<ApiResult<AppSettingsSnapshot>> saveSecurityAndAliases({
    required int largeAmountThresholdIdr,
    required bool biometricLockEnabled,
    required List<String> globalOwnerAliases,
    String? newGeminiApiKey,
  });

  Future<ApiResult<void>> completeOnboarding({
    required List<String> enabledSourceIds,
    required List<String> globalOwnerAliases,
  });

  Future<ApiResult<bool>> authenticateOwner();
}
