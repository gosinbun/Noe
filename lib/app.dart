import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/router/app_router.dart';
import 'package:noe/core/theme/noe_theme.dart';

/// Root widget aplikasi Noe (`MaterialApp.router` + `NoeThemeTokens`).
final class NoeApp extends ConsumerWidget {
  const NoeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Noe',
      debugShowCheckedModeBanner: false,
      theme: NoeTheme.build(),
      routerConfig: router,
    );
  }
}
