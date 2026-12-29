import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/presentation/providers/analytics_calculator.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/providers/repository_providers.dart';

export 'package:noe/presentation/providers/analytics_calculator.dart';

final NotifierProvider<AnalyticsPeriodController, AiPeriodType>
analyticsPeriodProvider = NotifierProvider<AnalyticsPeriodController, AiPeriodType>(
  AnalyticsPeriodController.new,
);

final class AnalyticsPeriodController extends Notifier<AiPeriodType> {
  @override
  AiPeriodType build() => AiPeriodType.monthly;

  void select(AiPeriodType period) => state = period;
}

final Provider<AnalyticsViewData?> analyticsViewDataProvider =
    Provider<AnalyticsViewData?>((ref) {
      final appState = ref.watch(appStateProvider);
      if (appState is! UiData<NoeAppSnapshot>) return null;
      return AnalyticsCalculator.compute(
        appState.value,
        ref.watch(analyticsPeriodProvider),
      );
    });

final NotifierProvider<AiSummaryController, UiState<AiSummaryModel>>
aiSummaryProvider = NotifierProvider<AiSummaryController, UiState<AiSummaryModel>>(
  AiSummaryController.new,
);

final class AiSummaryController extends Notifier<UiState<AiSummaryModel>> {
  DateTime? _lastGeneratedAt;

  @override
  UiState<AiSummaryModel> build() {
    final view = ref.watch(analyticsViewDataProvider);
    if (view == null) {
      return const UiEmpty<AiSummaryModel>(
        reason: 'Waiting for data',
        ctaLabel: 'Summarize now',
      );
    }
    final hasActivity =
        view.payload.expenseIdr > 0 || view.payload.incomeIdr > 0;
    if (!hasActivity) {
      return const UiEmpty<AiSummaryModel>(
        reason: 'No spending or income today — midnight 00:00 recap skips automatically.',
        ctaLabel: 'Summarize now',
      );
    }
    Future<void>.microtask(() => _loadOrAutoMidnightRecap(view));
    return const UiLoading<AiSummaryModel>();
  }

  /// Loads cached 00:00 daily recap or auto-populates it when spending/income exists.
  Future<void> _loadOrAutoMidnightRecap(AnalyticsViewData view) async {
    final repo = ref.read(aiSummaryRepositoryProvider);
    final cachedRes = await repo.getCachedSummary(
      periodType: view.periodType,
      payloadHash: view.payloadHash,
    );
    final cached = cachedRes.data;
    if (cached != null) {
      state = UiData<AiSummaryModel>(cached);
      return;
    }
    final res = await repo.generateSummary(
      payload: view.payload,
      periodStart: view.periodStart,
      periodEnd: view.periodEnd,
    );
    final data = res.data;
    if (res.success && data != null) {
      state = UiData<AiSummaryModel>(data);
    } else {
      state = UiError<AiSummaryModel>(
        errorCode: res.primaryErrorCode,
        userMessage: res.primaryErrorDetail,
      );
    }
  }

  Future<String?> generate({bool simulateRateLimit = false}) async {
    final view = ref.read(analyticsViewDataProvider);
    if (view == null) return null;
    if (view.payload.expenseIdr == 0 && view.payload.incomeIdr == 0) {
      return 'No spending or income to summarize in this period.';
    }
    final lastAt = _lastGeneratedAt;
    if (!simulateRateLimit &&
        lastAt != null &&
        DateTime.now().difference(lastAt).inSeconds < 10 &&
        state is! UiData<AiSummaryModel>) {
      return 'Please wait a moment before summarizing again (10s cooldown).';
    }
    state = const UiLoading<AiSummaryModel>();
    final res = await ref.read(aiSummaryRepositoryProvider).generateSummary(
      payload: view.payload,
      periodStart: view.periodStart,
      periodEnd: view.periodEnd,
      simulateRateLimit: simulateRateLimit,
    );
    final data = res.data;
    if (res.success && data != null) {
      _lastGeneratedAt = DateTime.now();
      state = UiData<AiSummaryModel>(data);
      return res.message;
    }
    state = UiError<AiSummaryModel>(
      errorCode: res.primaryErrorCode,
      userMessage: res.primaryErrorDetail,
    );
    return res.message;
  }
}
