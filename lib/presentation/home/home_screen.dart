import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/presentation/home/widgets/home_transactions_sheet.dart';
import 'package:noe/presentation/home/widgets/noe_hero_banners.dart';
import 'package:noe/presentation/home/widgets/noe_hero_header.dart';
import 'package:noe/presentation/modals/large_amount_confirm_dialog.dart';
import 'package:noe/presentation/modals/transaction_form_sheet.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_responsive_frame.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Screen 1 (Center Tab): Hybrid Dual-Surface Home with circular `!` review bubble.
final class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    NoeShellScrollHooks.attachHome(_scrollController);
  }

  @override
  void dispose() {
    NoeShellScrollHooks.detachHome(_scrollController);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openTxForm(
    BuildContext context,
    NoeAppSnapshot snap, {
    TransactionModel? edit,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (_) => TransactionFormSheet(snapshot: snap, editTransaction: edit),
    );
  }

  Future<void> _openConfirmDialog(
    BuildContext context,
    NoeAppSnapshot snap,
    TransactionModel tx,
  ) async {
    await showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (_) => LargeAmountConfirmDialog(
        transaction: tx,
        snapshot: snap,
        onEditRequested: () => _openTxForm(context, snap, edit: tx),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final navVisible = ref.watch(navVisibleProvider);
    final homeRevealTick = ref.watch(homeRevealTickProvider);
    final ctrl = ref.read(appStateProvider.notifier);

    return NoeResponsiveFrame(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gutter = NoeResponsiveFrame.gutterForWidth(constraints.maxWidth);
          final minSheetHeight = (constraints.maxHeight * 0.56).clamp(320.0, 900.0);
          return switch (appState) {
            UiLoading<NoeAppSnapshot>() => _buildSkeleton(context, gutter),
            UiError<NoeAppSnapshot>(userMessage: final msg) => Center(
              child: Padding(
                padding: EdgeInsets.all(gutter),
                child: NoeErrorStateCard(
                  title: 'Failed to load Home',
                  message: msg,
                  retryLabel: 'Reload',
                  onRetry: ctrl.reload,
                ),
              ),
            ),
            UiEmpty<NoeAppSnapshot>(reason: final reason) => Center(
              child: Padding(
                padding: EdgeInsets.all(gutter),
                child: NoeEmptyStateCard(
                  icon: Icons.receipt_long_rounded,
                  title: reason,
                  subtitle: 'Reload or add a transaction manually.',
                  ctaLabel: 'Reload',
                  onCta: ctrl.reload,
                ),
              ),
            ),
            UiData<NoeAppSnapshot>(value: final snap) => Stack(
              children: <Widget>[
                CustomScrollView(
                  controller: _scrollController,
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: <Widget>[
                    SliverToBoxAdapter(
                      child: NoeHeroHeader(
                        snapshot: snap,
                        gutter: gutter,
                        revealTick: homeRevealTick,
                        onOpenInbox: () => context.push('/inbox'),
                        onPrevMonth: () => ctrl.shiftMonth(-1),
                        onNextMonth: () => ctrl.shiftMonth(1),
                        onQuickManual: () => _openTxForm(context, snap),
                        onQuickAi: () {
                          ref.read(analyticsRevealTickProvider.notifier).trigger();
                          context.go('/analytics?focus=ai');
                        },
                        onOpenAccountsMorph: () {
                          if (MediaQuery.disableAnimationsOf(context)) {
                            context.go('/accounts');
                            return;
                          }
                          final rawRect = NoeCardAnchorKeys.captureRect(
                            NoeCardAnchorKeys.homePeekKey,
                          );
                          ref
                              .read(cardContinuityProvider.notifier)
                              .startFromHome(sourceRect: rawRect);
                        },
                        onFixListener: () => context.go('/settings?section=sources'),
                        onTapIncomeCard: () => ctrl.setTxFilter(HomeTxFilter.income),
                        onTapTransfersCard: () => ctrl.setTxFilter(HomeTxFilter.transfer),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: HomeTransactionsSheet(
                        snapshot: snap,
                        gutter: gutter,
                        minHeight: minSheetHeight,
                        revealTick: homeRevealTick,
                        onSelectFilter: ctrl.setTxFilter,
                        onSearchChanged: ctrl.setSearchQuery,
                        onClearAccountFilter: () => ctrl.setAccountFilter(null),
                        onTapTransaction: (tx) {
                          if (tx.status == TransactionStatus.pendingConfirmation) {
                            _openConfirmDialog(context, snap, tx);
                          } else {
                            _openTxForm(context, snap, edit: tx);
                          }
                        },
                        onAddManual: () => _openTxForm(context, snap),
                      ),
                    ),
                  ],
                ),
                PendingReviewBubble(
                  pendingCount: snap.pendingConfirmations.length,
                  navVisible: navVisible,
                  onTap: () {
                    if (snap.pendingConfirmations.isNotEmpty) {
                      _openConfirmDialog(
                        context,
                        snap,
                        snap.pendingConfirmations.first,
                      );
                    }
                  },
                ),
              ],
            ),
          };
        },
      ),
    );
  }

  Widget _buildSkeleton(BuildContext context, double gutter) {
    final tokens = context.noeTokens;
    return Column(
      children: <Widget>[
        Padding(
          padding: EdgeInsets.fromLTRB(gutter, 24, gutter, 24),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              NoeShimmerBar(height: 16, width: 140),
              SizedBox(height: 10),
              NoeShimmerBar(height: 36, width: 220),
              SizedBox(height: 18),
              NoeShimmerBar(height: 76, radius: NoeRadii.surfaceCard),
            ],
          ),
        ),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(gutter),
            decoration: BoxDecoration(
              color: tokens.lightSheet.bgSurface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(NoeRadii.sheetTop),
              ),
            ),
            child: Column(
              children: List<Widget>.generate(
                4,
                (_) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Container(
                    height: 54,
                    decoration: BoxDecoration(
                      color: tokens.lightSheet.bgSubtle,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
