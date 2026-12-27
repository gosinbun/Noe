import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';

/// Transaction type filter on the Home White Sheet.
enum HomeTxFilter { all, expense, transfer, income, pending }

/// Reactive combined foreground data snapshot for Noe.
final class NoeAppSnapshot {
  const NoeAppSnapshot({
    required this.accountGroups,
    required this.accounts,
    required this.sources,
    required this.categories,
    required this.allTransactions,
    required this.monthTransactions,
    required this.pendingConfirmations,
    required this.failedStaging,
    required this.parserRules,
    required this.csvLogs,
    required this.csvOutdated,
    required this.settings,
    required this.listenerHealth,
    required this.selectedMonth,
    required this.txFilter,
    required this.searchQuery,
    this.accountFilterId,
    required this.showAllInstitutions,
  });

  final List<AccountGroupModel> accountGroups;
  final List<AccountModel> accounts;
  final List<NotificationSourceModel> sources;
  final List<CategoryModel> categories;
  final List<TransactionModel> allTransactions;
  final List<TransactionModel> monthTransactions;
  final List<TransactionModel> pendingConfirmations;
  final List<StagingNotificationModel> failedStaging;
  final List<ParserRuleModel> parserRules;
  final List<CsvExportLogModel> csvLogs;
  final CsvOutdatedStatus csvOutdated;
  final AppSettingsSnapshot settings;
  final ListenerHealthModel listenerHealth;
  final DateTime selectedMonth;
  final HomeTxFilter txFilter;
  final String searchQuery;
  final String? accountFilterId;
  final bool showAllInstitutions;

  int get totalInboxAttention =>
      pendingConfirmations.length + failedStaging.length;

  int get monthConfirmedExpense => monthTransactions
      .where(
        (t) =>
            t.status == TransactionStatus.confirmed &&
            t.type == TransactionType.expense,
      )
      .fold(0, (sum, t) => sum + (t.amountIdr ?? 0));

  int get monthConfirmedIncome => monthTransactions
      .where(
        (t) =>
            t.status == TransactionStatus.confirmed &&
            t.type == TransactionType.income,
      )
      .fold(0, (sum, t) => sum + (t.amountIdr ?? 0));

  int get monthConfirmedTransfer => monthTransactions
      .where(
        (t) =>
            t.status == TransactionStatus.confirmed &&
            t.type == TransactionType.transfer,
      )
      .fold(0, (sum, t) => sum + (t.amountIdr ?? 0));

  int get monthConfirmedCount => monthTransactions
      .where((t) => t.status == TransactionStatus.confirmed)
      .length;

  AccountModel? accountById(String id) {
    for (final acc in accounts) {
      if (acc.id == id) return acc;
    }
    return null;
  }

  AccountGroupModel? groupById(String id) {
    for (final grp in accountGroups) {
      if (grp.id == id) return grp;
    }
    return null;
  }

  CategoryModel? categoryById(String? id) {
    if (id == null) return null;
    for (final cat in categories) {
      if (cat.id == id) return cat;
    }
    return null;
  }

  List<AccountGroupModel> get visibleAccountGroups {
    if (showAllInstitutions) return accountGroups;
    return accountGroups.where((grp) {
      if (grp.groupType == AccountGroupType.cash) return true;
      final hasEnabledSource = sources.any(
        (s) => s.accountGroupId == grp.id && s.isEnabled,
      );
      if (hasEnabledSource) return true;
      final accIds = accounts
          .where((a) => a.accountGroupId == grp.id)
          .map((a) => a.id)
          .toSet();
      return allTransactions.any(
        (t) =>
            accIds.contains(t.accountId) ||
            accIds.contains(t.destinationAccountId),
      );
    }).toList();
  }

  List<TransactionModel> get filteredHomeTransactions {
    final query = searchQuery.trim().toLowerCase();
    final filterAccIds = _matchingAccountIds(accountFilterId);

    return monthTransactions.where((tx) {
      if (txFilter == HomeTxFilter.pending) {
        if (tx.status != TransactionStatus.pendingConfirmation) return false;
      } else if (txFilter != HomeTxFilter.all) {
        if (tx.type.name != txFilter.name) return false;
      }
      if (filterAccIds != null) {
        final hitsSrc = filterAccIds.contains(tx.accountId);
        final hitsDest = filterAccIds.contains(tx.destinationAccountId);
        if (!hitsSrc && !hitsDest) return false;
      }
      if (query.isNotEmpty) {
        final accName = accountById(tx.accountId)?.name.toLowerCase() ?? '';
        final catName = categoryById(tx.categoryId)?.name.toLowerCase() ?? '';
        final match = tx.merchantName.toLowerCase().contains(query) ||
            accName.contains(query) ||
            catName.contains(query) ||
            tx.note.toLowerCase().contains(query);
        if (!match) return false;
      }
      return true;
    }).toList();
  }

  Set<String>? _matchingAccountIds(String? filterId) {
    if (filterId == null) return null;
    final matches = accounts
        .where((a) => a.accountGroupId == filterId || a.id == filterId)
        .map((a) => a.id)
        .toSet();
    return matches.isEmpty ? null : matches;
  }

  NoeAppSnapshot copyWith({
    DateTime? selectedMonth,
    HomeTxFilter? txFilter,
    String? searchQuery,
    String? accountFilterId,
    bool clearAccountFilter = false,
    bool? showAllInstitutions,
  }) {
    return NoeAppSnapshot(
      accountGroups: accountGroups,
      accounts: accounts,
      sources: sources,
      categories: categories,
      allTransactions: allTransactions,
      monthTransactions: monthTransactions,
      pendingConfirmations: pendingConfirmations,
      failedStaging: failedStaging,
      parserRules: parserRules,
      csvLogs: csvLogs,
      csvOutdated: csvOutdated,
      settings: settings,
      listenerHealth: listenerHealth,
      selectedMonth: selectedMonth ?? this.selectedMonth,
      txFilter: txFilter ?? this.txFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      accountFilterId: clearAccountFilter
          ? null
          : (accountFilterId ?? this.accountFilterId),
      showAllInstitutions: showAllInstitutions ?? this.showAllInstitutions,
    );
  }
}
