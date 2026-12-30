import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/presentation/modals/large_amount_confirm_dialog.dart';
import 'package:noe/presentation/modals/transaction_form_sheet.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/providers/repository_providers.dart';

/// Post-auth launch intent router & foreground EventChannel handler (`ARCHITECTURE.md §3 & §5.2`).
final class ShellIntentCoordinator {
  const ShellIntentCoordinator._();

  static Future<void> handlePostAuthIntents({
    required BuildContext context,
    required WidgetRef ref,
  }) async {
    await ref.read(appStateProvider.notifier).reload();
    if (!context.mounted) return;

    final res = await ref.read(nativeBridgeRepositoryProvider).consumeLaunchIntent();
    final intent = res.data;
    if (!context.mounted) return;
    if (intent != null && intent.hasAction) {
      if (intent.action == 'open_failed_parse') {
        final sid = intent.stagingId;
        unawaited(
          context.push(
            sid != null ? '/inbox?tab=failed&stagingId=$sid' : '/inbox?tab=failed',
          ),
        );
        return;
      }
      if (intent.action == 'open_listener_settings') {
        context.go('/settings?section=sources');
        return;
      }
      if (intent.action == 'open_analytics_recap') {
        context.go('/analytics?focus=ai');
        return;
      }
    }

    final appState = ref.read(appStateProvider);
    if (appState is UiData<NoeAppSnapshot> &&
        appState.value.pendingConfirmations.isNotEmpty) {
      final firstPending = appState.value.pendingConfirmations.first;
      await showDialog<void>(
        context: context,
        useRootNavigator: true,
        builder: (ctx) => LargeAmountConfirmDialog(
          transaction: firstPending,
          snapshot: appState.value,
          onEditRequested: () {
            showModalBottomSheet<void>(
              context: context,
              useRootNavigator: true,
              isScrollControlled: true,
              builder: (_) => TransactionFormSheet(
                snapshot: appState.value,
                editTransaction: firstPending,
              ),
            );
          },
        ),
      );
    }
  }
}
