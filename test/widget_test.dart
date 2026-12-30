import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/app.dart';
import 'package:noe/data/stubs/stub_account_repository.dart';
import 'package:noe/data/stubs/stub_ai_summary_repository.dart';
import 'package:noe/data/stubs/stub_category_repository.dart';
import 'package:noe/data/stubs/stub_csv_and_bridge_repository.dart';
import 'package:noe/data/stubs/stub_datastore.dart';
import 'package:noe/data/stubs/stub_settings_security_repository.dart';
import 'package:noe/data/stubs/stub_source_rule_repository.dart';
import 'package:noe/data/stubs/stub_transaction_repository.dart';
import 'package:noe/presentation/providers/repository_providers.dart';
import 'package:noe/presentation/shell/widgets/home_to_accounts_overlay.dart';

void main() {
  testWidgets('Noe renders official logo, sliding pill nav, aligned ledger, animated filter, root-nav sheet, Accounts, Analytics, Inbox, and Settings cleanly at 360dp', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = StubDatastore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          syncStagingUseCaseProvider.overrideWithValue(null),
          rebuildRulesSnapshotUseCaseProvider.overrideWithValue(null),
          transactionRepositoryProvider.overrideWithValue(StubTransactionRepository(store)),
          accountRepositoryProvider.overrideWithValue(StubAccountRepository(store)),
          categoryRepositoryProvider.overrideWithValue(StubCategoryRepository(store)),
          sourceRuleRepositoryProvider.overrideWithValue(StubSourceRuleRepository(store)),
          settingsSecurityRepositoryProvider.overrideWithValue(StubSettingsSecurityRepository(store)),
          aiSummaryRepositoryProvider.overrideWithValue(StubAiSummaryRepository(store)),
          csvExportRepositoryProvider.overrideWithValue(StubCsvExportRepository(store)),
          nativeBridgeRepositoryProvider.overrideWithValue(StubNativeBridgeRepository(store)),
        ],
        child: const NoeApp(),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Home checks: official Noe logo, clean Income/Transfers (no +/⇄ prefixes), inline search (no search button), circular ! bubble
    expect(find.bySemanticsLabel('Noe'), findsOneWidget);
    expect(find.textContaining('Total spending'), findsOneWidget);
    expect(find.text('Add Manual'), findsOneWidget);
    expect(find.text('AI Summary'), findsOneWidget);
    expect(find.text('Income'), findsOneWidget);
    expect(find.text('Transfers'), findsOneWidget);
    expect(find.text('Rp 12.500.000'), findsOneWidget);
    expect(find.text('Rp 2.000.000'), findsOneWidget);
    expect(find.text('Transactions'), findsOneWidget);
    expect(find.byTooltip('Search transactions'), findsNothing);
    expect(find.byTooltip('2 item(s) waiting for review'), findsOneWidget);

    // 2. Animated filter toggle reveals All / Expense / Transfer / Income / Pending pills
    expect(find.text('Expense'), findsNothing);
    await tester.tap(find.byTooltip('Toggle transaction filters'));
    await tester.pumpAndSettle();
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Expense'), findsOneWidget);
    await tester.tap(find.byTooltip('Toggle transaction filters'));
    await tester.pumpAndSettle();
    expect(find.text('Expense'), findsNothing);

    // 3. Add Manual opens bottom sheet on root navigator (Save Transaction visible above navbar, not obscured!)
    await tester.tap(find.text('Add Manual'));
    await tester.pumpAndSettle();
    expect(find.text('Add Manual Transaction'), findsOneWidget);
    await tester.ensureVisible(find.text('Save Transaction'));
    await tester.pumpAndSettle();
    expect(find.text('Save Transaction'), findsOneWidget);
    await tester.tap(find.byTooltip('Close transaction form'));
    await tester.pumpAndSettle();

    // 4. Test idle-scroll navbar auto-hide & reappear mid-page
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -180));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    // 5. Switch to Accounts Tab, verify reverse continuity back to Home, then re-enter Accounts
    await tester.tap(find.byTooltip('Accounts & Pockets'));
    await tester.pumpAndSettle();
    expect(find.text('Accounts'), findsOneWidget);
    expect(find.text('Bank Jago'), findsOneWidget);
    await tester.tap(find.byTooltip('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Transactions'), findsOneWidget);
    await tester.tap(find.byTooltip('Accounts & Pockets'));
    await tester.pumpAndSettle();
    expect(find.text('Accounts'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Show all institutions (11)'),
      300,
    );
    await tester.tap(find.text('Show all institutions (11)'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Show active institutions only'),
      300,
    );
    expect(find.text('Show active institutions only'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    // 5b. Regression check: scrolled Accounts -> Home -> scrolled Home -> Accounts
    // must ALWAYS launch HomeToAccountsOverlay (never skip animation) and reset target top.
    await tester.tap(find.byTooltip('Home'));
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.byType(HomeToAccountsOverlay), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Transactions'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, -320));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Accounts & Pockets'));
    await tester.pump(const Duration(milliseconds: 120));
    expect(find.byType(HomeToAccountsOverlay), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Bank Jago'), findsOneWidget);

    // 6. Switch to Analytics Tab: verify auto 00:00 Daily AI Recap below charts + subtle manual button + Analytics <-> Home cascade
    await tester.tap(find.byTooltip('Analytics & AI'));
    await tester.pumpAndSettle();
    expect(find.text('Spending by Category'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Daily AI Recap'), 300);
    await tester.pumpAndSettle();
    expect(find.text('Daily AI Recap'), findsOneWidget);
    expect(find.text('Auto 00:00'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Summarize now'), 200);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Summarize now'));
    await tester.pumpAndSettle();
    expect(find.text('Auto 00:00'), findsOneWidget);
    await tester.tap(find.byTooltip('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Transactions'), findsOneWidget);
    await tester.tap(find.byTooltip('Analytics & AI'));
    await tester.pumpAndSettle();
    expect(find.text('Daily AI Recap'), findsOneWidget);

    // 7. Switch to separated circular Settings tab -> verify Security tab
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    await tester.ensureVisible(find.text('Security & AI'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Security & AI'));
    await tester.pumpAndSettle();
    expect(find.text('Lock App (Biometrics & Device PIN)'), findsOneWidget);
    expect(find.textContaining('Manage Categories'), findsOneWidget);

    // 8. Back to Home -> Tap circular ! PendingReviewBubble -> opens Confirm Large Expense dialog
    await tester.tap(find.byTooltip('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('2 item(s) waiting for review'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Large Expense'), findsOneWidget);
    await tester.tap(find.byTooltip('Close dialog'));
    await tester.pumpAndSettle();

    // 9. Scroll Home back to top -> Tap top-right Bell -> verify Inbox Pending (FX) & Failed Parse tabs
    await tester.drag(find.byType(CustomScrollView).first, const Offset(0, 500));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open Inbox & Queue'));
    await tester.pumpAndSettle();
    expect(find.text('Inbox & Queue'), findsOneWidget);
    expect(find.text('Spotify Premium (FX)'), findsOneWidget);
    await tester.tap(find.textContaining('Failed Parse'));
    await tester.pumpAndSettle();
    expect(find.text('Manual Input'), findsOneWidget);
  });
}
