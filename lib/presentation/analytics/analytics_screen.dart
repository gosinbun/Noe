import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/presentation/analytics/widgets/analytics_charts_section.dart';
import 'package:noe/presentation/analytics/widgets/analytics_kpi_header.dart';
import 'package:noe/presentation/analytics/widgets/gemini_summary_card.dart';
import 'package:noe/presentation/analytics/widgets/transfer_history_section.dart';
import 'package:noe/presentation/modals/transaction_form_sheet.dart';
import 'package:noe/presentation/providers/analytics_controller.dart';
import 'package:noe/presentation/providers/app_mutations_controller.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_cascade_reveal.dart';
import 'package:noe/presentation/shared/noe_responsive_frame.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Screen 3 (Tab Kiri): Analisis, Transfer Terpisah & Gemini AI Summarizer (≤ 250 baris).
final class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key, this.focusAi = false});

  final bool focusAi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appStateProvider);
    final viewData = ref.watch(analyticsViewDataProvider);
    final selectedPeriod = ref.watch(analyticsPeriodProvider);
    final revealTick = ref.watch(analyticsRevealTickProvider);
    final bottomSpacer =
        NoeSpacing.bottomNavSafeSpacer + MediaQuery.viewPaddingOf(context).bottom;

    return NoeResponsiveFrame(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gutter = NoeResponsiveFrame.gutterForWidth(constraints.maxWidth);
          if (appState is UiLoading<NoeAppSnapshot> || viewData == null) {
            return ListView(
              padding: EdgeInsets.fromLTRB(gutter, 16, gutter, bottomSpacer),
              children: const <Widget>[
                NoeShimmerBar(height: 88, radius: NoeRadii.surfaceCard),
                SizedBox(height: 14),
                NoeShimmerBar(height: 160, radius: NoeRadii.institutionCard),
                SizedBox(height: 14),
                NoeShimmerBar(height: 210, radius: NoeRadii.institutionCard),
              ],
            );
          }
          if (appState is UiError<NoeAppSnapshot>) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(gutter),
                child: NoeErrorStateCard(
                  title: 'Failed to load analytics',
                  message: appState.userMessage,
                  retryLabel: 'Reload',
                  onRetry: ref.read(appStateProvider.notifier).reload,
                ),
              ),
            );
          }
          if (appState is! UiData<NoeAppSnapshot>) return const SizedBox.shrink();

          final snap = appState.value;
          final payload = viewData.payload;

          return ListView(
            padding: EdgeInsets.fromLTRB(gutter, 16, gutter, bottomSpacer),
            children: <Widget>[
              AnalyticsKpiHeader(
                selectedPeriod: selectedPeriod,
                revealTick: revealTick,
                onSelectPeriod: ref.read(analyticsPeriodProvider.notifier).select,
                expenseIdr: payload.expenseIdr,
                incomeIdr: payload.incomeIdr,
                netCashflowIdr: payload.netCashflowIdr,
                transferIdr: payload.internalTransfersExcludedIdr,
              ),
              const SizedBox(height: 16),
              AnalyticsChartsSection(viewData: viewData, revealTick: revealTick),
              const SizedBox(height: 16),
              NoeCascadeReveal(
                index: 6,
                revealTick: revealTick,
                child: GeminiSummaryCard(viewData: viewData),
              ),
              const SizedBox(height: 16),
              NoeCascadeReveal(
                index: 7,
                revealTick: revealTick,
                child: TransferHistorySection(
                  transfers: viewData.transfers,
                  snapshot: snap,
                  onEditTransfer: (tx) {
                    showModalBottomSheet<void>(
                      context: context,
                      useRootNavigator: true,
                      isScrollControlled: true,
                      builder: (_) => TransactionFormSheet(
                        snapshot: snap,
                        editTransaction: tx,
                      ),
                    );
                  },
                  onDeleteTransfer: (tx) async {
                    final res = await ref
                        .read(appMutationsProvider)
                        .deleteTransaction(tx.id);
                    if (context.mounted) {
                      showNoeFeedback(context, res.message, isError: !res.success);
                    }
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
