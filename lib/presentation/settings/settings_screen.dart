import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/settings/widgets/settings_csv_tab.dart';
import 'package:noe/presentation/settings/widgets/settings_rules_tab.dart';
import 'package:noe/presentation/settings/widgets/settings_security_tab.dart';
import 'package:noe/presentation/settings/widgets/settings_sources_tab.dart';
import 'package:noe/presentation/shared/noe_responsive_frame.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';
import 'package:noe/presentation/shell/widgets/settings_reveal_overlay.dart';

/// Screen 5: Settings (4 sub-tabs: Sources, Parser Rules, CSV Archive, Security & AI).
final class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({
    super.key,
    this.initialSection = 'sources',
    this.staggerEntrance = false,
  });

  final String initialSection;
  final bool staggerEntrance;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late String _activeTab = widget.initialSection;

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSection != oldWidget.initialSection &&
        widget.initialSection.isNotEmpty) {
      _activeTab = widget.initialSection;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final appState = ref.watch(appStateProvider);
    final pad = MediaQuery.viewPaddingOf(context);
    const tabs = <(String, String)>[
      ('sources', 'Sources'),
      ('rules', 'Parser Rules'),
      ('csv', 'CSV Archive'),
      ('security', 'Security & AI'),
    ];

    return ColoredBox(
      color: dark.bgCanvas,
      child: NoeResponsiveFrame(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gutter = NoeResponsiveFrame.gutterForWidth(constraints.maxWidth);
            return ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                gutter,
                16,
                gutter,
                NoeSpacing.bottomNavSafeSpacer + pad.bottom,
              ),
              children: <Widget>[
                SettingsStaggerItem(
                  index: 0,
                  enabled: widget.staggerEntrance,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Settings',
                        style: NoeTypography.sectionTitle(color: dark.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Listener, Parser Rules, CSV Archive & Security',
                        style: NoeTypography.caption(color: dark.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SettingsStaggerItem(
                  index: 1,
                  enabled: widget.staggerEntrance,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: tabs.map((tab) {
                        final active = _activeTab == tab.$1;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: NoePillButton(
                            label: tab.$2,
                            backgroundColor: active
                                ? tokens.lightSheet.bgSurface
                                : dark.bgElevated,
                            foregroundColor: active
                                ? tokens.lightSheet.textPrimary
                                : dark.textSecondary,
                            borderColor: active ? null : dark.borderSubtle,
                            onPressed: () => setState(() => _activeTab = tab.$1),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                switch (appState) {
                  UiLoading<NoeAppSnapshot>() => const Column(
                    children: <Widget>[
                      NoeShimmerBar(height: 140, radius: NoeRadii.surfaceCard),
                      SizedBox(height: 12),
                      NoeShimmerBar(height: 180, radius: NoeRadii.surfaceCard),
                    ],
                  ),
                  UiError<NoeAppSnapshot>(userMessage: final msg) =>
                    NoeErrorStateCard(
                      title: 'Failed to load settings',
                      message: msg,
                      onRetry: ref.read(appStateProvider.notifier).reload,
                    ),
                  UiEmpty<NoeAppSnapshot>() => const SizedBox.shrink(),
                  UiData<NoeAppSnapshot>(value: final snap) => switch (_activeTab) {
                    'rules' => SettingsStaggerItem(
                      index: 2,
                      enabled: widget.staggerEntrance,
                      child: SettingsRulesTab(snapshot: snap),
                    ),
                    'csv' => SettingsStaggerItem(
                      index: 2,
                      enabled: widget.staggerEntrance,
                      child: SettingsCsvTab(snapshot: snap),
                    ),
                    'security' => SettingsStaggerItem(
                      index: 2,
                      enabled: widget.staggerEntrance,
                      child: SettingsSecurityTab(snapshot: snap),
                    ),
                    _ => SettingsSourcesTab(
                      snapshot: snap,
                      staggerEntrance: widget.staggerEntrance,
                    ),
                  },
                },
                const NoeKeyboardSpacer(),
              ],
            );
          },
        ),
      ),
    );
  }
}
