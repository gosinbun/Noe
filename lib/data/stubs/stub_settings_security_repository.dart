import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/stubs/stub_datastore.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/repositories/settings_and_rules_repository.dart';

/// Stub Local Settings, Android Keystore Gemini API Key, and OS Biometric Lock.
final class StubSettingsSecurityRepository implements SettingsSecurityRepository {
  StubSettingsSecurityRepository(this._store);

  final StubDatastore _store;

  @override
  Future<ApiResult<AppSettingsSnapshot>> fetchSettings() async {
    return ApiResult.ok(_store.settings);
  }

  @override
  Future<ApiResult<AppSettingsSnapshot>> saveSecurityAndAliases({
    required int largeAmountThresholdIdr,
    required bool biometricLockEnabled,
    required List<String> globalOwnerAliases,
    String? newGeminiApiKey,
  }) async {
    if (largeAmountThresholdIdr < 50000) {
      return ApiResult.fail(
        message: 'Large amount threshold must be at least Rp 50.000.',
        code: 'INVALID_THRESHOLD',
      );
    }
    if (newGeminiApiKey != null) {
      final trimmed = newGeminiApiKey.trim();
      _store.storedGeminiApiKey = trimmed.isEmpty ? null : trimmed;
    }
    _store.settings = _store.settings.copyWith(
      largeAmountThresholdIdr: largeAmountThresholdIdr,
      biometricLockEnabled: biometricLockEnabled,
      globalOwnerAliases: globalOwnerAliases,
      hasGeminiApiKey: (_store.storedGeminiApiKey ?? '').isNotEmpty,
    );
    return ApiResult.ok(
      _store.settings,
      message: 'Security, owner aliases & Keystore settings saved.',
    );
  }

  @override
  Future<ApiResult<void>> completeOnboarding({
    required List<String> enabledSourceIds,
    required List<String> globalOwnerAliases,
  }) async {
    final enabledSet = enabledSourceIds.toSet();
    for (var i = 0; i < _store.sources.length; i++) {
      final src = _store.sources[i];
      _store.sources[i] = src.copyWith(
        isEnabled: enabledSet.contains(src.id),
        updatedAt: DateTime.now(),
      );
    }
    _store.settings = _store.settings.copyWith(
      globalOwnerAliases: globalOwnerAliases,
      onboardingCompleted: true,
    );
    return ApiResult.ok(null, message: 'Initial setup complete & Kotlin snapshot synced.');
  }

  @override
  Future<ApiResult<bool>> authenticateOwner() async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    return ApiResult.ok(true, message: 'Biometric / device PIN verified.');
  }
}
