import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/presentation/modals/biometric_lock_overlay.dart';
import 'package:noe/presentation/modals/large_amount_confirm_dialog.dart';
import 'package:noe/presentation/modals/transaction_form_sheet.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/providers/repository_providers.dart';
import 'package:noe/presentation/shell/widgets/floating_capsule_nav.dart';
import 'package:noe/presentation/shell/widgets/shell_transition_layer.dart';

/// Main shell host for 4 tabs (`Analytics` | `Home` | `Accounts` | `Settings`)
/// with choreographed transitions: Home<->Accounts card flight, Home<->Analytics
/// top-down slow reveal, and Settings circular ripple reveal.
final class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen>
    with WidgetsBindingObserver {
  Timer? _idleTimer;
  final ValueNotifier<double> _settingsRippleProgress = ValueNotifier<double>(0.0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _idleTimer?.cancel();
    _settingsRippleProgress.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final appData = ref.read(appStateProvider);
    final lockEnabled = switch (appData) {
      UiData<NoeAppSnapshot>(value: final v) => v.settings.biometricLockEnabled,
      _ => true,
    };
    if (state == AppLifecycleState.paused) {
      ref.read(appLockProvider.notifier).onAppPaused();
    } else if (state == AppLifecycleState.resumed) {
      ref.read(appLockProvider.notifier).onAppResumed(lockEnabled: lockEnabled);
      if (!ref.read(appLockProvider)) {
        Future<void>.microtask(_handlePostAuthIntents);
      }
    }
  }

  Future<void> _handlePostAuthIntents() async {
    final res = await ref.read(nativeBridgeRepositoryProvider).consumeLaunchIntent();
    final intent = res.data;
    if (!mounted) return;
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

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) return false;
    if (ref.read(cardContinuityProvider).active ||
        ref.read(settingsRevealProvider).active) {
      return false;
    }
    final navCtrl = ref.read(navVisibleProvider.notifier);

    if (notification is ScrollStartNotification ||
        (notification is ScrollUpdateNotification &&
            (notification.scrollDelta?.abs() ?? 0) > 0.5) ||
        (notification is UserScrollNotification &&
            notification.direction != ScrollDirection.idle)) {
      _idleTimer?.cancel();
      navCtrl.setVisible(false);
    } else if (notification is ScrollEndNotification) {
      _idleTimer?.cancel();
      _idleTimer = Timer(NoeMotion.navIdleDelay, () {
        if (mounted) ref.read(navVisibleProvider.notifier).setVisible(true);
      });
    }
    return false;
  }

  void _onSelectTab(int index) {
    _idleTimer?.cancel();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final continuity = ref.read(cardContinuityProvider);
    final prev = continuity.active
        ? (continuity.reverse ? 1 : 2)
        : widget.navigationShell.currentIndex;
    ref.read(cardContinuityProvider.notifier).finish();
    ref.read(settingsRevealProvider.notifier).finish();
    _settingsRippleProgress.value = 0.0;
    ref.read(navVisibleProvider.notifier).setVisible(true);
    final animationsEnabled = !MediaQuery.disableAnimationsOf(context);
    final mq = MediaQuery.of(context);
    final screenH = mq.size.height;
    final safeTop = mq.padding.top;

    // Home <-> Analytics: element-by-element top-to-bottom cascade reveal.
    if (animationsEnabled && prev == 1 && index == 0) {
      ref.read(analyticsRevealTickProvider.notifier).trigger();
      widget.navigationShell.goBranch(0, initialLocation: false);
      return;
    }
    if (animationsEnabled && prev == 0 && index == 1) {
      ref.read(homeRevealTickProvider.notifier).trigger();
      widget.navigationShell.goBranch(1, initialLocation: false);
      return;
    }

    if (prev == 1 && index == 2 && animationsEnabled) {
      final raw = NoeCardAnchorKeys.captureRect(NoeCardAnchorKeys.homePeekKey);
      final visible = !continuity.active && NoeShellScrollHooks.homeOffset < 24 &&
          raw != null && raw.top >= safeTop - 4 && raw.bottom <= screenH - 40;
      ref.read(cardContinuityProvider.notifier).startFromHome(sourceRect: visible ? raw : null);
      return;
    }

    if (prev == 2 && index == 1 && animationsEnabled) {
      final rects = List<Rect?>.generate(
        3,
        (i) => NoeCardAnchorKeys.captureRect(NoeCardAnchorKeys.accountSlotKeys[i]),
      );
      final first = rects[0];
      final live = !continuity.active && NoeShellScrollHooks.accountsOffset < 32 &&
          first != null && first.top >= safeTop - 16 && first.top < screenH * 0.65;
      ref.read(cardContinuityProvider.notifier).startToHome(accountRects: live ? rects : null);
      return;
    }

    if (index == 3 && prev != 3 && animationsEnabled) {
      final btnRect = NoeCardAnchorKeys.captureRect(NoeCardAnchorKeys.settingsButtonKey);
      ref.read(settingsRevealProvider.notifier).start(origin: btnRect?.center);
      return;
    }

    if (index == 2 && prev != 2) {
      ref.read(accountsMorphTickProvider.notifier).triggerMorph();
    }
    widget.navigationShell.goBranch(index, initialLocation: index == prev);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final navVisible = ref.watch(navVisibleProvider);
    final isLocked = ref.watch(appLockProvider);
    final continuity = ref.watch(cardContinuityProvider);
    final settingsReveal = ref.watch(settingsRevealProvider);
    final displayNavIndex = settingsReveal.active
        ? 3
        : (continuity.active
            ? (continuity.reverse ? 1 : 2)
            : widget.navigationShell.currentIndex);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: tokens.dark.bgCanvas,
      body: Stack(
        children: <Widget>[
          ShellDepthPushHost(
            progressListenable: _settingsRippleProgress,
            child: SafeArea(
              top: true,
              bottom: false,
              child: NotificationListener<ScrollNotification>(
                onNotification: _onScrollNotification,
                child: widget.navigationShell,
              ),
            ),
          ),
          ShellTransitionLayer(
            settingsRippleProgress: _settingsRippleProgress,
            onGoBranch: (idx) {
              if (mounted) {
                widget.navigationShell.goBranch(idx, initialLocation: false);
              }
            },
          ),
          FloatingCapsuleNavBar(
            currentIndex: displayNavIndex,
            isVisible: navVisible,
            onSelectTab: _onSelectTab,
          ),
          if (isLocked)
            BiometricLockOverlay(onUnlocked: _handlePostAuthIntents),
        ],
      ),
    );
  }
}
