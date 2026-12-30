import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/data/security/biometric_auth_service.dart';
import 'package:noe/data/security/keystore_service.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/repositories/settings_and_rules_repository.dart';
import 'package:noe/domain/usecases/rebuild_rules_snapshot_usecase.dart';

/// Production `SettingsSecurityRepository`: Drift `app_settings` + Android Keystore + `local_auth`.
final class DriftSettingsSecurityRepository implements SettingsSecurityRepository {
  const DriftSettingsSecurityRepository({
    required this.db,
    required this.keystore,
    required this.biometrics,
    required this.rebuildSnapshot,
  });

  final NoeDatabase db;
  final KeystoreService keystore;
  final BiometricAuthService biometrics;
  final RebuildRulesSnapshotUseCase rebuildSnapshot;

  @override
  Future<ApiResult<AppSettingsSnapshot>> fetchSettings() async {
    try {
      final rows = await db.select(db.appSettingsTable).get();
      final map = <String, String>{for (final r in rows) r.key: r.value};
      final hasKey = await keystore.hasGeminiApiKey();

      final mutatedMs = int.tryParse(map['last_confirmed_ledger_mutated_at'] ?? '');
      final healthyMs = int.tryParse(map['last_listener_healthy_at'] ?? '');

      return ApiResult.ok(
        AppSettingsSnapshot(
          largeAmountThresholdIdr:
              int.tryParse(map['large_amount_threshold_idr'] ?? '') ?? 500000,
          biometricLockEnabled: (map['biometric_lock_enabled'] ?? 'true') == 'true',
          globalOwnerAliases: _decodeAliases(map['global_owner_aliases_json']),
          onboardingCompleted: (map['onboarding_completed'] ?? 'false') == 'true',
          hasGeminiApiKey: hasKey,
          lastConfirmedLedgerMutatedAt: mutatedMs != null
              ? DateTime.fromMillisecondsSinceEpoch(mutatedMs)
              : null,
          lastListenerHealthyAt: healthyMs != null
              ? DateTime.fromMillisecondsSinceEpoch(healthyMs)
              : null,
        ),
      );
    } catch (_) {
      return ApiResult.fail(message: 'Failed to load settings.', code: 'DB_READ_ERROR');
    }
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
    try {
      if (newGeminiApiKey != null) {
        await keystore.writeGeminiApiKey(newGeminiApiKey);
      }
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      await db.transaction(() async {
        await _put('large_amount_threshold_idr', largeAmountThresholdIdr.toString(), nowMs);
        await _put('biometric_lock_enabled', biometricLockEnabled.toString(), nowMs);
        await _put('global_owner_aliases_json', jsonEncode(globalOwnerAliases), nowMs);
      });
      await rebuildSnapshot.execute();
      final fresh = await fetchSettings();
      final data = fresh.data;
      if (data == null) {
        return ApiResult.fail(message: fresh.message, code: fresh.primaryErrorCode);
      }
      return ApiResult.ok(
        data,
        message: 'Security, owner aliases & Android Keystore settings saved.',
      );
    } catch (_) {
      return ApiResult.fail(
        message: 'Failed to save security settings.',
        code: 'SETTINGS_WRITE_ERROR',
      );
    }
  }

  @override
  Future<ApiResult<void>> completeOnboarding({
    required List<String> enabledSourceIds,
    required List<String> globalOwnerAliases,
  }) async {
    try {
      final enabledSet = enabledSourceIds.toSet();
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      await db.transaction(() async {
        final sources = await db.select(db.notificationSourcesTable).get();
        for (final s in sources) {
          await (db.update(db.notificationSourcesTable)..where((t) => t.id.equals(s.id)))
              .write(
                NotificationSourcesTableCompanion(
                  isEnabled: Value<bool>(enabledSet.contains(s.id)),
                  updatedAt: Value<int>(nowMs),
                ),
              );
        }
        await _put('global_owner_aliases_json', jsonEncode(globalOwnerAliases), nowMs);
        await _put('onboarding_completed', 'true', nowMs);
      });
      await rebuildSnapshot.execute();
      return ApiResult.ok(null, message: 'Setup complete & Kotlin snapshot synced.');
    } catch (_) {
      return ApiResult.fail(
        message: 'Failed to save onboarding setup.',
        code: 'ONBOARDING_WRITE_ERROR',
      );
    }
  }

  @override
  Future<ApiResult<bool>> authenticateOwner() => biometrics.authenticateOwner();

  Future<void> _put(String key, String value, int nowMs) async {
    await db.into(db.appSettingsTable).insertOnConflictUpdate(
      AppSettingsTableCompanion.insert(key: key, value: value, updatedAt: nowMs),
    );
  }

  List<String> _decodeAliases(String? raw) {
    if (raw == null || raw.isEmpty) return const <String>[];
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
      // Safe fallback
    }
    return const <String>[];
  }
}
