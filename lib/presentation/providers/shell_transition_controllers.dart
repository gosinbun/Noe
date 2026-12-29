import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Shared layout anchor keys for shell-level continuity and ripple transitions.
final class NoeCardAnchorKeys {
  const NoeCardAnchorKeys._();

  static final GlobalKey homePeekKey = GlobalKey();
  static final GlobalKey settingsButtonKey = GlobalKey();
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

/// Lifecycle-safe scroll controller hooks so Home <-> Accounts card continuity
/// always lands on the live top cards regardless of prior scroll position.
final class NoeShellScrollHooks {
  NoeShellScrollHooks._();

  static ScrollController? _home;
  static ScrollController? _accounts;

  static void attachHome(ScrollController c) => _home = c;
  static void detachHome(ScrollController c) {
    if (identical(_home, c)) _home = null;
  }

  static void attachAccounts(ScrollController c) => _accounts = c;
  static void detachAccounts(ScrollController c) {
    if (identical(_accounts, c)) _accounts = null;
  }

  static double get homeOffset =>
      (_home?.hasClients ?? false) ? _home!.offset : 0.0;

  static double get accountsOffset =>
      (_accounts?.hasClients ?? false) ? _accounts!.offset : 0.0;

  static void resetHomeToTop() {
    final c = _home;
    if (c != null && c.hasClients && c.offset > 0) c.jumpTo(0.0);
  }

  static void resetAccountsToTop() {
    final c = _accounts;
    if (c != null && c.hasClients && c.offset > 0) c.jumpTo(0.0);
  }
}

/// Shared-element card flight state between Home <-> Accounts & Pockets.
@immutable
final class CardContinuityState {
  const CardContinuityState({
    this.active = false,
    this.reverse = false,
    this.sourceRect,
    this.initialAccountRects,
    this.flightId = 0,
  });

  final bool active;
  final bool reverse;
  final Rect? sourceRect;
  final List<Rect?>? initialAccountRects;
  final int flightId;
}

/// Circular ripple reveal state when opening Settings from the navbar button.
@immutable
final class SettingsRevealState {
  const SettingsRevealState({
    this.active = false,
    this.origin,
    this.revealId = 0,
  });

  final bool active;
  final Offset? origin;
  final int revealId;
}

final NotifierProvider<CardContinuityController, CardContinuityState>
cardContinuityProvider =
    NotifierProvider<CardContinuityController, CardContinuityState>(
      CardContinuityController.new,
    );

final NotifierProvider<SettingsRevealController, SettingsRevealState>
settingsRevealProvider =
    NotifierProvider<SettingsRevealController, SettingsRevealState>(
      SettingsRevealController.new,
    );

/// Element-by-element top-down cascade tick when entering Analytics from Home.
final NotifierProvider<CascadeTickController, int> analyticsRevealTickProvider =
    NotifierProvider<CascadeTickController, int>(CascadeTickController.new);

/// Element-by-element top-down cascade tick when returning to Home from Analytics.
final NotifierProvider<CascadeTickController, int> homeRevealTickProvider =
    NotifierProvider<CascadeTickController, int>(CascadeTickController.new);

final class CascadeTickController extends Notifier<int> {
  @override
  int build() => 0;

  void trigger() => state = state + 1;
}

final class CardContinuityController extends Notifier<CardContinuityState> {
  @override
  CardContinuityState build() => const CardContinuityState();

  void startFromHome({Rect? sourceRect}) {
    state = CardContinuityState(
      active: true,
      reverse: false,
      sourceRect: sourceRect,
      flightId: state.flightId + 1,
    );
  }

  void startToHome({List<Rect?>? accountRects}) {
    state = CardContinuityState(
      active: true,
      reverse: true,
      initialAccountRects: accountRects,
      flightId: state.flightId + 1,
    );
  }

  void finish() {
    if (!state.active) return;
    state = CardContinuityState(flightId: state.flightId);
  }
}

final class SettingsRevealController extends Notifier<SettingsRevealState> {
  @override
  SettingsRevealState build() => const SettingsRevealState();

  void start({Offset? origin}) {
    state = SettingsRevealState(
      active: true,
      origin: origin,
      revealId: state.revealId + 1,
    );
  }

  void finish() {
    if (!state.active) return;
    state = SettingsRevealState(revealId: state.revealId);
  }
}
