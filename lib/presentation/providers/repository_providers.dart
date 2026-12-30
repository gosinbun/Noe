import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noe/data/bridge/native_bridge_datasource.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/data/remote/gemini_api_client.dart';
import 'package:noe/data/repositories/android_native_bridge_repository.dart';
import 'package:noe/data/repositories/drift_account_repository.dart';
import 'package:noe/data/repositories/drift_ai_summary_repository.dart';
import 'package:noe/data/repositories/drift_category_repository.dart';
import 'package:noe/data/repositories/drift_csv_export_repository.dart';
import 'package:noe/data/repositories/drift_settings_security_repository.dart';
import 'package:noe/data/repositories/drift_source_rule_repository.dart';
import 'package:noe/data/repositories/drift_transaction_repository.dart';
import 'package:noe/data/security/biometric_auth_service.dart';
import 'package:noe/data/security/keystore_service.dart';
import 'package:noe/domain/repositories/account_repository.dart';
import 'package:noe/domain/repositories/analytics_export_repository.dart';
import 'package:noe/domain/repositories/settings_and_rules_repository.dart';
import 'package:noe/domain/repositories/transaction_repository.dart';
import 'package:noe/domain/usecases/export_csv_usecase.dart';
import 'package:noe/domain/usecases/generate_ai_summary_usecase.dart';
import 'package:noe/domain/usecases/rebuild_rules_snapshot_usecase.dart';
import 'package:noe/domain/usecases/sync_staging_usecase.dart';
import 'package:noe/domain/usecases/test_parser_rule_usecase.dart';

/// Production Riverpod DI container (Step 5: real Drift SQLite + Kotlin Bridge + Keystore + Gemini).
final Provider<NoeDatabase> noeDatabaseProvider = Provider<NoeDatabase>((ref) {
  final db = NoeDatabase();
  ref.onDispose(db.close);
  return db;
});

final Provider<NativeBridgeDatasource> nativeBridgeDatasourceProvider =
    Provider<NativeBridgeDatasource>((ref) => const NativeBridgeDatasource());

final Provider<KeystoreService> keystoreServiceProvider =
    Provider<KeystoreService>((ref) => AndroidKeystoreService());

final Provider<BiometricAuthService> biometricAuthServiceProvider =
    Provider<BiometricAuthService>((ref) => AndroidBiometricAuthService());

final Provider<GeminiApiClient> geminiApiClientProvider =
    Provider<GeminiApiClient>((ref) => GeminiApiClient());

final Provider<RebuildRulesSnapshotUseCase?> rebuildRulesSnapshotUseCaseProvider =
    Provider<RebuildRulesSnapshotUseCase?>(
      (ref) => RebuildRulesSnapshotUseCase(
        ref.watch(noeDatabaseProvider),
        ref.watch(nativeBridgeDatasourceProvider),
      ),
    );

final Provider<SyncStagingUseCase?> syncStagingUseCaseProvider =
    Provider<SyncStagingUseCase?>(
      (ref) => SyncStagingUseCase(
        ref.watch(noeDatabaseProvider),
        ref.watch(nativeBridgeRepositoryProvider),
      ),
    );

final Provider<GenerateAiSummaryUseCase> generateAiSummaryUseCaseProvider =
    Provider<GenerateAiSummaryUseCase>(
      (ref) => GenerateAiSummaryUseCase(
        db: ref.watch(noeDatabaseProvider),
        keystore: ref.watch(keystoreServiceProvider),
        client: ref.watch(geminiApiClientProvider),
      ),
    );

final Provider<ExportCsvUseCase> exportCsvUseCaseProvider =
    Provider<ExportCsvUseCase>(
      (ref) => ExportCsvUseCase(
        db: ref.watch(noeDatabaseProvider),
        bridge: ref.watch(nativeBridgeDatasourceProvider),
      ),
    );

final Provider<TransactionRepository> transactionRepositoryProvider =
    Provider<TransactionRepository>(
      (ref) => DriftTransactionRepository(ref.watch(noeDatabaseProvider)),
    );

final Provider<AccountRepository> accountRepositoryProvider =
    Provider<AccountRepository>(
      (ref) => DriftAccountRepository(
        ref.watch(noeDatabaseProvider),
        ref.watch(rebuildRulesSnapshotUseCaseProvider) ??
            RebuildRulesSnapshotUseCase(
              ref.watch(noeDatabaseProvider),
              ref.watch(nativeBridgeDatasourceProvider),
            ),
      ),
    );

final Provider<CategoryRepository> categoryRepositoryProvider =
    Provider<CategoryRepository>(
      (ref) => DriftCategoryRepository(ref.watch(noeDatabaseProvider)),
    );

final Provider<SourceRuleRepository> sourceRuleRepositoryProvider =
    Provider<SourceRuleRepository>(
      (ref) => DriftSourceRuleRepository(
        ref.watch(noeDatabaseProvider),
        ref.watch(rebuildRulesSnapshotUseCaseProvider) ??
            RebuildRulesSnapshotUseCase(
              ref.watch(noeDatabaseProvider),
              ref.watch(nativeBridgeDatasourceProvider),
            ),
      ),
    );

final Provider<SettingsSecurityRepository> settingsSecurityRepositoryProvider =
    Provider<SettingsSecurityRepository>(
      (ref) => DriftSettingsSecurityRepository(
        db: ref.watch(noeDatabaseProvider),
        keystore: ref.watch(keystoreServiceProvider),
        biometrics: ref.watch(biometricAuthServiceProvider),
        rebuildSnapshot:
            ref.watch(rebuildRulesSnapshotUseCaseProvider) ??
            RebuildRulesSnapshotUseCase(
              ref.watch(noeDatabaseProvider),
              ref.watch(nativeBridgeDatasourceProvider),
            ),
      ),
    );

final Provider<AiSummaryRepository> aiSummaryRepositoryProvider =
    Provider<AiSummaryRepository>(
      (ref) => DriftAiSummaryRepository(
        ref.watch(generateAiSummaryUseCaseProvider),
      ),
    );

final Provider<CsvExportRepository> csvExportRepositoryProvider =
    Provider<CsvExportRepository>(
      (ref) => DriftCsvExportRepository(
        ref.watch(noeDatabaseProvider),
        ref.watch(exportCsvUseCaseProvider),
      ),
    );

final Provider<NativeBridgeRepository> nativeBridgeRepositoryProvider =
    Provider<NativeBridgeRepository>(
      (ref) => AndroidNativeBridgeRepository(
        ref.watch(nativeBridgeDatasourceProvider),
      ),
    );

final Provider<TestParserRuleUseCase> testParserRuleUseCaseProvider =
    Provider<TestParserRuleUseCase>((ref) => const TestParserRuleUseCase());
