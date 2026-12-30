import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/providers/repository_providers.dart';

export 'package:noe/presentation/providers/ui_shell_controllers.dart';

/// Main reactive app state controller (`UiState<NoeAppSnapshot>`, ≤ 200 lines).
/// Drains pending Kotlin `parsed_ready` notifications & syncs initial `rules_snapshot.json`.
final NotifierProvider<AppStateController, UiState<NoeAppSnapshot>>
appStateProvider = NotifierProvider<AppStateController, UiState<NoeAppSnapshot>>(
  AppStateController.new,
);

final class AppStateController extends Notifier<UiState<NoeAppSnapshot>> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  HomeTxFilter _txFilter = HomeTxFilter.all;
  String _searchQuery = '';
  String? _accountFilterId;
  bool _showAllInstitutions = false;
  bool _snapshotSyncedOnce = false;

  @override
  UiState<NoeAppSnapshot> build() {
    Future<void>.microtask(reload);
    return const UiLoading<NoeAppSnapshot>();
  }

  Future<void> reload() async {
    final hasPrev = state is UiData<NoeAppSnapshot>;
    if (!hasPrev) state = const UiLoading<NoeAppSnapshot>();

    final syncUseCase = ref.read(syncStagingUseCaseProvider);
    if (syncUseCase != null) {
      await syncUseCase.execute();
    }
    if (!_snapshotSyncedOnce) {
      _snapshotSyncedOnce = true;
      await ref.read(rebuildRulesSnapshotUseCaseProvider)?.execute();
    }

    final txRepo = ref.read(transactionRepositoryProvider);
    final accRepo = ref.read(accountRepositoryProvider);
    final catRepo = ref.read(categoryRepositoryProvider);
    final srcRepo = ref.read(sourceRuleRepositoryProvider);
    final setRepo = ref.read(settingsSecurityRepositoryProvider);
    final csvRepo = ref.read(csvExportRepositoryProvider);
    final bridge = ref.read(nativeBridgeRepositoryProvider);

    final groups = (await accRepo.fetchAccountGroups()).data;
    final accounts = (await accRepo.fetchAccounts()).data;
    final sources = (await srcRepo.fetchSources()).data;
    final categories = (await catRepo.fetchCategories()).data;
    final allTx = (await txRepo.fetchAll(searchAllMonths: true)).data;
    final monthTx = (await txRepo.fetchAll(monthFilter: _selectedMonth)).data;
    final pending = (await txRepo.fetchPendingConfirmations()).data;
    final failed = (await bridge.getFailedStaging()).data;
    final rules = (await srcRepo.fetchParserRules()).data;
    final logs = (await csvRepo.fetchLogs()).data;
    final outdated = (await csvRepo.checkOutdatedStatus()).data;
    final settings = (await setRepo.fetchSettings()).data;
    final health = (await bridge.getListenerHealth()).data;

    if (groups == null ||
        accounts == null ||
        sources == null ||
        categories == null ||
        allTx == null ||
        monthTx == null ||
        pending == null ||
        failed == null ||
        rules == null ||
        logs == null ||
        outdated == null ||
        settings == null ||
        health == null) {
      state = const UiError<NoeAppSnapshot>(
        errorCode: 'LOCAL_LOAD_ERROR',
        userMessage: 'Failed to load local Noe data. Please reload.',
      );
      return;
    }

    state = UiData<NoeAppSnapshot>(
      NoeAppSnapshot(
        accountGroups: groups,
        accounts: accounts,
        sources: sources,
        categories: categories,
        allTransactions: allTx,
        monthTransactions: monthTx,
        pendingConfirmations: pending,
        failedStaging: failed,
        parserRules: rules,
        csvLogs: logs,
        csvOutdated: outdated,
        settings: settings,
        listenerHealth: health,
        selectedMonth: _selectedMonth,
        txFilter: _txFilter,
        searchQuery: _searchQuery,
        accountFilterId: _accountFilterId,
        showAllInstitutions: _showAllInstitutions,
      ),
    );
  }

  Future<void> shiftMonth(int deltaMonths) async {
    _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + deltaMonths);
    await reload();
  }

  void setTxFilter(HomeTxFilter filter) {
    _txFilter = filter;
    _updateCurrent((s) => s.copyWith(txFilter: filter));
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _updateCurrent((s) => s.copyWith(searchQuery: query));
  }

  void setAccountFilter(String? id) {
    _accountFilterId = id;
    _txFilter = HomeTxFilter.all;
    _updateCurrent(
      (s) => s.copyWith(
        accountFilterId: id,
        clearAccountFilter: id == null,
        txFilter: HomeTxFilter.all,
      ),
    );
  }

  void toggleShowAllInstitutions() {
    _showAllInstitutions = !_showAllInstitutions;
    _updateCurrent((s) => s.copyWith(showAllInstitutions: _showAllInstitutions));
  }

  void _updateCurrent(NoeAppSnapshot Function(NoeAppSnapshot) transform) {
    final current = state;
    if (current is UiData<NoeAppSnapshot>) {
      state = UiData<NoeAppSnapshot>(transform(current.value));
    }
  }
}
