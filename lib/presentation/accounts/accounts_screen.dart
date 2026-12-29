import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/presentation/accounts/widgets/account_detail_sheet.dart';
import 'package:noe/presentation/accounts/widgets/accounts_card_deck.dart';
import 'package:noe/presentation/modals/add_edit_pocket_modal.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_responsive_frame.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Screen 2 (Tab Kanan): Daftar 11 Institusi & Multi-Kantong dengan Morph Animation (`DESIGN.md` §4.3).
final class AccountsScreen extends ConsumerStatefulWidget {
  const AccountsScreen({super.key});

  @override
  ConsumerState<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends ConsumerState<AccountsScreen> {
  late final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    NoeShellScrollHooks.attachAccounts(_scrollController);
  }

  @override
  void dispose() {
    NoeShellScrollHooks.detachAccounts(_scrollController);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openPocketModal(
    BuildContext context,
    NoeAppSnapshot snap, {
    String? groupId,
    AccountModel? editAccount,
  }) async {
    await showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (_) => AddEditPocketModal(
        snapshot: snap,
        initialGroupId: groupId,
        editAccount: editAccount,
      ),
    );
  }

  Future<void> _openDetail(
    BuildContext context,
    NoeAppSnapshot snap,
    AccountGroupModel group,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetCtx) => AccountDetailSheet(
        group: group,
        snapshot: snap,
        onAddPocket: () {
          Navigator.of(sheetCtx).pop();
          _openPocketModal(context, snap, groupId: group.id);
        },
        onEditPocket: (acc) {
          Navigator.of(sheetCtx).pop();
          _openPocketModal(context, snap, editAccount: acc);
        },
        onFilterPocket: (accId) {
          Navigator.of(sheetCtx).pop();
          ref.read(appStateProvider.notifier).setAccountFilter(accId);
          context.go('/home');
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final morphTick = ref.watch(accountsMorphTickProvider);
    final tokens = context.noeTokens;
    final bottomSpacer =
        NoeSpacing.bottomNavSafeSpacer + MediaQuery.viewPaddingOf(context).bottom;

    return NoeResponsiveFrame(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gutter = NoeResponsiveFrame.gutterForWidth(constraints.maxWidth);
          return switch (appState) {
            UiLoading<NoeAppSnapshot>() => ListView(
              padding: EdgeInsets.fromLTRB(gutter, 16, gutter, bottomSpacer),
              children: const <Widget>[
                NoeShimmerBar(height: 170, radius: NoeRadii.institutionCard),
                SizedBox(height: 16),
                NoeShimmerBar(height: 170, radius: NoeRadii.institutionCard),
                SizedBox(height: 16),
                NoeShimmerBar(height: 170, radius: NoeRadii.institutionCard),
              ],
            ),
            UiError<NoeAppSnapshot>(userMessage: final msg) => Center(
              child: Padding(
                padding: EdgeInsets.all(gutter),
                child: NoeErrorStateCard(
                  title: 'Failed to load accounts',
                  message: msg,
                  onRetry: ref.read(appStateProvider.notifier).reload,
                ),
              ),
            ),
            UiEmpty<NoeAppSnapshot>(reason: final reason) => Center(
              child: Padding(
                padding: EdgeInsets.all(gutter),
                child: NoeEmptyStateCard(
                  icon: Icons.account_balance_wallet_rounded,
                  title: reason,
                  subtitle: 'Enable a bank source or add a manual pocket.',
                ),
              ),
            ),
            UiData<NoeAppSnapshot>(value: final snap) =>
              _buildContent(context, snap, morphTick, gutter, bottomSpacer, tokens),
          };
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    NoeAppSnapshot snap,
    int morphTick,
    double gutter,
    double bottomSpacer,
    NoeThemeTokens tokens,
  ) {
    final visible = snap.visibleAccountGroups;
    final confirmedExpenses = snap.monthTransactions
        .where(
          (t) =>
              t.status == TransactionStatus.confirmed &&
              t.type == TransactionType.expense,
        )
        .toList();

    return ListView(
      controller: _scrollController,
      padding: EdgeInsets.fromLTRB(gutter, 16, gutter, bottomSpacer),
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Accounts',
                    style: NoeTypography.screenTitle(color: tokens.dark.textPrimary),
                  ),
                  Text(
                    'Total spending per institution & pocket',
                    style: NoeTypography.caption(
                      color: tokens.dark.textSecondary,
                      size: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            NoePillButton(
              label: 'Add Pocket',
              icon: Icons.add_rounded,
              backgroundColor: tokens.lightSheet.bgSurface,
              foregroundColor: tokens.lightSheet.textPrimary,
              onPressed: () => _openPocketModal(context, snap, groupId: 'grp_jago'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (visible.isEmpty)
          NoeEmptyStateCard(
            icon: Icons.account_balance_rounded,
            title: 'No active institutions yet',
            subtitle: 'Show all 11 built-in institutions or add a custom pocket.',
            ctaLabel: 'Show All (${snap.accountGroups.length})',
            onCta: ref.read(appStateProvider.notifier).toggleShowAllInstitutions,
          )
        else
          AccountsCardDeck(
            morphTick: morphTick,
            entries: visible.map((grp) {
              final childIds = snap.accounts
                  .where((a) => !a.isArchived && a.accountGroupId == grp.id)
                  .map((a) => a.id)
                  .toSet();
              final grpTxs = confirmedExpenses
                  .where((t) => childIds.contains(t.accountId))
                  .toList();
              final grpTotal = grpTxs.fold(0, (s, t) => s + (t.amountIdr ?? 0));
              final listenerActive = snap.sources.any(
                (s) => s.accountGroupId == grp.id && s.isEnabled,
              );
              return AccountCardEntry(
                group: grp,
                pocketCount: childIds.length,
                totalExpenseIdr: grpTotal,
                confirmedTxCount: grpTxs.length,
                listenerActive: listenerActive,
                onOpenDetail: () => _openDetail(context, snap, grp),
                onFilterTransactions: () {
                  ref.read(appStateProvider.notifier).setAccountFilter(grp.id);
                  context.go('/home');
                },
              );
            }).toList(),
          ),
        const SizedBox(height: 4),
        NoePillButton(
          label: snap.showAllInstitutions
              ? 'Show active institutions only'
              : 'Show all institutions (${snap.accountGroups.length})',
          expanded: true,
          backgroundColor: tokens.dark.bgElevated,
          foregroundColor: tokens.dark.textSecondary,
          borderColor: tokens.dark.borderSubtle,
          onPressed: ref.read(appStateProvider.notifier).toggleShowAllInstitutions,
        ),
      ],
    );
  }
}
