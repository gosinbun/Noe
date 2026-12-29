import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/presentation/modals/restricted_settings_guide_modal.dart';
import 'package:noe/presentation/providers/app_mutations_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/providers/repository_providers.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';
import 'package:noe/presentation/shell/widgets/settings_reveal_overlay.dart';

/// Settings sub-tab 1: Android Listener Health & 11-institution allowlist.
final class SettingsSourcesTab extends ConsumerWidget {
  const SettingsSourcesTab({
    super.key,
    required this.snapshot,
    this.staggerEntrance = false,
  });

  final NoeAppSnapshot snapshot;
  final bool staggerEntrance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final healthy = snapshot.listenerHealth.isHealthy;
    final enabledCount = snapshot.sources.where((s) => s.isEnabled).length;

    return Column(
      children: <Widget>[
        SettingsStaggerItem(
          index: 2,
          enabled: staggerEntrance,
          child: Material(
          color: dark.bgElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
            side: BorderSide(color: dark.borderSubtle),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Android Listener Health',
                        style: NoeTypography.listTitle(color: dark.textPrimary),
                      ),
                    ),
                    const SizedBox(width: 8),
                    NoeStatusBadge(
                      label: healthy ? 'Active' : 'Disconnected',
                      tone: healthy ? NoeBadgeTone.active : NoeBadgeTone.error,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'BIND_NOTIFICATION_LISTENER_SERVICE & Restricted Settings (Android 13–15+) monitored by a native Kotlin background service (0% FlutterEngine).',
                  style: NoeTypography.caption(color: dark.textSecondary, size: 12),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    NoePillButton(
                      label: 'Check Listener',
                      backgroundColor: dark.bgCardSubtle,
                      foregroundColor: dark.textPrimary,
                      borderColor: dark.borderSubtle,
                      onPressed: () async {
                        final res = await ref
                            .read(nativeBridgeRepositoryProvider)
                            .getListenerHealth();
                        if (!context.mounted) return;
                        final ok = res.data?.isHealthy ?? false;
                        showNoeFeedback(
                          context,
                          ok
                              ? 'NotificationListenerService is connected & healthy.'
                              : 'Service is unbound! Open the Restricted Settings guide.',
                          isError: !ok,
                        );
                      },
                    ),
                    NoePillButton(
                      label: 'Restricted Settings Guide',
                      backgroundColor: dark.bgCardSubtle,
                      foregroundColor: dark.textSecondary,
                      borderColor: dark.borderSubtle,
                      onPressed: () {
                        showDialog<void>(
                          context: context,
                          useRootNavigator: true,
                          builder: (_) => const RestrictedSettingsGuideModal(),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        ),
        const SizedBox(height: 14),
        SettingsStaggerItem(
          index: 3,
          enabled: staggerEntrance,
          child: Material(
          color: dark.bgElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
            side: BorderSide(color: dark.borderSubtle),
          ),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Bank & E-Wallet Allowlist',
                            style: NoeTypography.listTitle(color: dark.textPrimary),
                          ),
                          Text(
                            'Apps outside this list are dropped in Kotlin RAM',
                            style: NoeTypography.caption(color: dark.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$enabledCount/${snapshot.sources.length} active',
                      style: NoeTypography.caption(
                        color: tokens.semantic.netPositiveDark,
                        size: 12,
                        weight: FontWeight.w700,
                        tabular: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...snapshot.sources.map((src) {
                  return SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      src.appLabel,
                      style: NoeTypography.listTitle(
                        color: dark.textPrimary,
                        size: 13,
                      ),
                    ),
                    subtitle: Text(
                      src.packageName,
                      style: NoeTypography.mono(color: dark.textMuted, size: 10),
                    ),
                    value: src.isEnabled,
                    onChanged: (v) async {
                      final res = await ref
                          .read(appMutationsProvider)
                          .toggleSource(src.id, v);
                      if (context.mounted) {
                        showNoeFeedback(context, res.message, isError: !res.success);
                      }
                    },
                  );
                }),
              ],
            ),
          ),
        ),
        ),
      ],
    );
  }
}
