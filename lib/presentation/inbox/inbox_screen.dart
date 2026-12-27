import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/presentation/inbox/widgets/inbox_failed_list.dart';
import 'package:noe/presentation/inbox/widgets/inbox_pending_list.dart';
import 'package:noe/presentation/modals/large_amount_confirm_dialog.dart';
import 'package:noe/presentation/modals/transaction_form_sheet.dart';
import 'package:noe/presentation/providers/app_mutations_controller.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_responsive_frame.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Screen 4: Pusat Antrean & Notifikasi (Perlu Konfirmasi & Gagal Catat, ≤ 250 baris).
final class InboxScreen extends ConsumerStatefulWidget {
  const InboxScreen({super.key, this.initialTab = 'pending', this.stagingId});

  final String initialTab;
  final int? stagingId;

  @override
  ConsumerState<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends ConsumerState<InboxScreen> {
  late bool _isPendingTab = widget.initialTab != 'failed';
  bool _handledDeepLink = false;

  void _maybeOpenDeepLinkSheet(NoeAppSnapshot snap) {
    final targetId = widget.stagingId;
    if (_handledDeepLink || targetId == null) return;
    _handledDeepLink = true;
    final found = snap.failedStaging.where((f) => f.id == targetId).firstOrNull;
    if (found == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showModalBottomSheet<void>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        builder: (_) => TransactionFormSheet(snapshot: snap, failedItem: found),
      );
    });
  }

  Future<void> _openConfirm(NoeAppSnapshot snap, TransactionModel tx) async {
    await showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (_) => LargeAmountConfirmDialog(
        transaction: tx,
        snapshot: snap,
        onEditRequested: () {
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final appState = ref.watch(appStateProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: dark.bgCanvas,
      body: SafeArea(
        top: true,
        bottom: false,
        child: NoeResponsiveFrame(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final gutter = NoeResponsiveFrame.gutterForWidth(constraints.maxWidth);
              if (appState is UiData<NoeAppSnapshot>) {
                _maybeOpenDeepLinkSheet(appState.value);
              }
              return ListView(
                padding: EdgeInsets.fromLTRB(gutter, 14, gutter, 32),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    NoeIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Back to Home',
                      onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/home'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Inbox & Queue',
                            style: NoeTypography.sectionTitle(color: dark.textPrimary),
                          ),
                          Text(
                            'Large amount reviews, offline FX & failed parses',
                            style: NoeTypography.caption(color: dark.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                switch (appState) {
                  UiLoading<NoeAppSnapshot>() => const Column(
                    children: <Widget>[
                      NoeShimmerBar(height: 110, radius: NoeRadii.surfaceCard),
                      SizedBox(height: 12),
                      NoeShimmerBar(height: 110, radius: NoeRadii.surfaceCard),
                    ],
                  ),
                  UiError<NoeAppSnapshot>(userMessage: final msg) =>
                    NoeErrorStateCard(
                      title: 'Failed to load queue',
                      message: msg,
                      retryLabel: 'Sync Again',
                      onRetry: ref.read(appStateProvider.notifier).reload,
                    ),
                  UiEmpty<NoeAppSnapshot>() => const NoeEmptyStateCard(
                    icon: Icons.check_circle_outline_rounded,
                    title: 'Queue is empty',
                    subtitle: 'Nothing waiting for your action.',
                  ),
                  UiData<NoeAppSnapshot>(value: final snap) =>
                    _buildTabsAndList(context, snap),
                },
              ],
            );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTabsAndList(BuildContext context, NoeAppSnapshot snap) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;

    return Column(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: dark.bgElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: dark.borderSubtle),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: NoePillButton(
                  label: 'Needs Review (${snap.pendingConfirmations.length})',
                  expanded: true,
                  backgroundColor: _isPendingTab
                      ? tokens.lightSheet.bgSurface
                      : dark.transparent,
                  foregroundColor: _isPendingTab
                      ? tokens.lightSheet.textPrimary
                      : dark.textSecondary,
                  onPressed: () => setState(() => _isPendingTab = true),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: NoePillButton(
                  label: 'Failed Parse (${snap.failedStaging.length})',
                  expanded: true,
                  backgroundColor: !_isPendingTab
                      ? tokens.lightSheet.bgSurface
                      : dark.transparent,
                  foregroundColor: !_isPendingTab
                      ? tokens.lightSheet.textPrimary
                      : dark.textSecondary,
                  onPressed: () => setState(() => _isPendingTab = false),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_isPendingTab)
          InboxPendingList(
            snapshot: snap,
            onQuickConfirm: (tx) async {
              if (tx.amountIdr == null) {
                await _openConfirm(snap, tx);
                return;
              }
              final res = await ref.read(appMutationsProvider).confirmPending(
                transactionId: tx.id,
                targetType: TransactionType.expense,
              );
              if (context.mounted) {
                showNoeFeedback(context, res.message, isError: !res.success);
              }
            },
            onOpenOptions: (tx) => _openConfirm(snap, tx),
          )
        else
          InboxFailedList(
            items: snap.failedStaging,
            onResolveManual: (f) {
              showModalBottomSheet<void>(
                context: context,
                useRootNavigator: true,
                isScrollControlled: true,
                builder: (_) => TransactionFormSheet(snapshot: snap, failedItem: f),
              );
            },
            onDismiss: (f) async {
              final res = await ref
                  .read(appMutationsProvider)
                  .dismissFailedStaging(f.id);
              if (context.mounted) {
                showNoeFeedback(context, res.message, isError: !res.success);
              }
            },
          ),
      ],
    );
  }
}
