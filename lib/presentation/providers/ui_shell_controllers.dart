import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:noe/presentation/providers/shell_transition_controllers.dart';

/// FloatingCapsuleNavBar visibility state (auto-hides during scroll, reappears when idle).
final NotifierProvider<NavVisibilityController, bool> navVisibleProvider =
    NotifierProvider<NavVisibilityController, bool>(NavVisibilityController.new);

/// Fallback entrance trigger when entering Accounts from non-Home tabs (Analytics/Settings).
final NotifierProvider<AccountsMorphController, int> accountsMorphTickProvider =
    NotifierProvider<AccountsMorphController, int>(AccountsMorphController.new);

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
