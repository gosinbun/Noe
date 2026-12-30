import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/presentation/accounts/accounts_screen.dart';
import 'package:noe/presentation/analytics/analytics_screen.dart';
import 'package:noe/presentation/home/home_screen.dart';
import 'package:noe/presentation/inbox/inbox_screen.dart';
import 'package:noe/presentation/onboarding/onboarding_screen.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/settings/settings_screen.dart';
import 'package:noe/presentation/shell/main_shell_screen.dart';

/// Declarative `go_router` with OnboardingGate + 4 shell branches
/// (`Analytics` | `Home` | `Accounts` | `Settings`).
final Provider<GoRouter> appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  bool? lastOnboardingDone;

  ref.listen<UiState<NoeAppSnapshot>>(appStateProvider, (_, next) {
    if (next is UiData<NoeAppSnapshot>) {
      final done = next.value.settings.onboardingCompleted;
      if (lastOnboardingDone != done) {
        lastOnboardingDone = done;
        refresh.value = refresh.value + 1;
      }
    }
  });
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/home',
    refreshListenable: refresh,
    redirect: (context, state) {
      final appState = ref.read(appStateProvider);
      if (appState is UiData<NoeAppSnapshot>) {
        final done = appState.value.settings.onboardingCompleted;
        if (!done && state.matchedLocation != '/onboarding') {
          return '/onboarding';
        }
        if (done && state.matchedLocation == '/onboarding') {
          return '/home';
        }
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/analytics',
                builder: (context, state) => AnalyticsScreen(
                  focusAi: state.uri.queryParameters['focus'] == 'ai',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/accounts',
                builder: (context, state) => const AccountsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/settings',
                builder: (context, state) {
                  final section = state.uri.queryParameters['section'] ?? 'sources';
                  return SettingsScreen(initialSection: section);
                },
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/inbox',
        builder: (context, state) {
          final tab = state.uri.queryParameters['tab'] ?? 'pending';
          final sid = int.tryParse(state.uri.queryParameters['stagingId'] ?? '');
          return InboxScreen(initialTab: tab, stagingId: sid);
        },
      ),
    ],
  );
});
