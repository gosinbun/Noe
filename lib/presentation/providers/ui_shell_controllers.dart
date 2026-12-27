import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shared layout anchor keys for continuous Home peeking-stack -> Accounts card handoff.
final class NoeCardAnchorKeys {
  const NoeCardAnchorKeys._();

  static final GlobalKey homePeekKey = GlobalKey();
  static final List<GlobalKey> accountSlotKeys = <GlobalKey>[
    GlobalKey(),
    GlobalKey(),
    GlobalKey(),
  ];

  static Rect? captureRect(GlobalKey key) {
    final obj = key.currentContext?.findRenderObject();
    if (obj is RenderBox && obj.hasSize && obj.attached) {
      return obj.localToGlobal(Offset.zero) & obj.size;
    }
    return null;
  }
}

/// State for the live shared-element card flight from Home -> Accounts & Pockets.
@immutable
final class CardContinuityState {
  const CardContinuityState({
    this.active = false,
    this.sourceRect,
    this.flightId = 0,
  });

  final bool active;
  final Rect? sourceRect;
  final int flightId;
}

/// FloatingCapsuleNavBar visibility state (auto-hides during scroll, reappears when idle).
final NotifierProvider<NavVisibilityController, bool> navVisibleProvider =
    NotifierProvider<NavVisibilityController, bool>(NavVisibilityController.new);

/// Fallback entrance trigger when entering Accounts from non-Home tabs (Analytics/Settings).
final NotifierProvider<AccountsMorphController, int> accountsMorphTickProvider =
    NotifierProvider<AccountsMorphController, int>(AccountsMorphController.new);

/// Shared-element Home -> Accounts card continuity state.
final NotifierProvider<CardContinuityController, CardContinuityState>
cardContinuityProvider =
    NotifierProvider<CardContinuityController, CardContinuityState>(
      CardContinuityController.new,
    );

/// Biometric / Device PIN lock screen state with > 30s auto-relock.
final NotifierProvider<AppLockController, bool> appLockProvider =
    NotifierProvider<AppLockController, bool>(AppLockController.new);

final class NavVisibilityController extends Notifier<bool> {
  @override
  bool build() => true;

  void setVisible(bool visible) {
    if (state != visible) state = visible;
  }
}

final class AccountsMorphController extends Notifier<int> {
  @override
  int build() => 0;

  void triggerMorph() => state = state + 1;
}

final class CardContinuityController extends Notifier<CardContinuityState> {
  @override
  CardContinuityState build() => const CardContinuityState();

  void startFromHome({Rect? sourceRect}) {
    if (state.active) return;
    state = CardContinuityState(
      active: true,
      sourceRect: sourceRect,
      flightId: state.flightId + 1,
    );
  }

  void finish() {
    if (!state.active) return;
    state = CardContinuityState(
      active: false,
      sourceRect: null,
      flightId: state.flightId,
    );
  }
}

final class AppLockController extends Notifier<bool> {
  DateTime? _pausedAt;

  @override
  bool build() => false;

  void lockNow() => state = true;

  void unlock() {
    _pausedAt = null;
    state = false;
  }

  void onAppPaused() {
    _pausedAt = DateTime.now();
  }

  void onAppResumed({required bool lockEnabled}) {
    if (!lockEnabled) return;
    final paused = _pausedAt;
    if (paused != null && DateTime.now().difference(paused).inSeconds > 30) {
      state = true;
    }
    _pausedAt = null;
  }
}
