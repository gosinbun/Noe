import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noe/data/stubs/stub_account_repository.dart';
import 'package:noe/data/stubs/stub_ai_summary_repository.dart';
import 'package:noe/data/stubs/stub_category_repository.dart';
import 'package:noe/data/stubs/stub_csv_and_bridge_repository.dart';
import 'package:noe/data/stubs/stub_datastore.dart';
import 'package:noe/data/stubs/stub_settings_security_repository.dart';
import 'package:noe/data/stubs/stub_source_rule_repository.dart';
import 'package:noe/data/stubs/stub_transaction_repository.dart';
import 'package:noe/domain/repositories/account_repository.dart';
import 'package:noe/domain/repositories/analytics_export_repository.dart';
import 'package:noe/domain/repositories/settings_and_rules_repository.dart';
import 'package:noe/domain/repositories/transaction_repository.dart';
import 'package:noe/domain/usecases/test_parser_rule_usecase.dart';

/// DI Container Riverpod — di Step 5 cukup tukar Stub ke Drift/Kotlin/Gemini asli.
final Provider<StubDatastore> stubDatastoreProvider = Provider<StubDatastore>(
  (ref) => StubDatastore(),
);

final Provider<TransactionRepository> transactionRepositoryProvider =
    Provider<TransactionRepository>(
      (ref) => StubTransactionRepository(ref.watch(stubDatastoreProvider)),
    );

final Provider<AccountRepository> accountRepositoryProvider =
    Provider<AccountRepository>(
      (ref) => StubAccountRepository(ref.watch(stubDatastoreProvider)),
    );

final Provider<CategoryRepository> categoryRepositoryProvider =
    Provider<CategoryRepository>(
      (ref) => StubCategoryRepository(ref.watch(stubDatastoreProvider)),
    );

final Provider<SourceRuleRepository> sourceRuleRepositoryProvider =
    Provider<SourceRuleRepository>(
      (ref) => StubSourceRuleRepository(ref.watch(stubDatastoreProvider)),
    );

final Provider<SettingsSecurityRepository> settingsSecurityRepositoryProvider =
    Provider<SettingsSecurityRepository>(
      (ref) => StubSettingsSecurityRepository(ref.watch(stubDatastoreProvider)),
    );

final Provider<AiSummaryRepository> aiSummaryRepositoryProvider =
    Provider<AiSummaryRepository>(
      (ref) => StubAiSummaryRepository(ref.watch(stubDatastoreProvider)),
    );

final Provider<CsvExportRepository> csvExportRepositoryProvider =
    Provider<CsvExportRepository>(
      (ref) => StubCsvExportRepository(ref.watch(stubDatastoreProvider)),
    );

final Provider<NativeBridgeRepository> nativeBridgeRepositoryProvider =
    Provider<NativeBridgeRepository>(
      (ref) => StubNativeBridgeRepository(ref.watch(stubDatastoreProvider)),
    );

final Provider<TestParserRuleUseCase> testParserRuleUseCaseProvider =
    Provider<TestParserRuleUseCase>((ref) => const TestParserRuleUseCase());
