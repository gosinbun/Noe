import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Steps 1–3 content views for `OnboardingScreen`.
final class OnboardingWelcomeStep extends StatelessWidget {
  const OnboardingWelcomeStep({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.noeTokens.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset(
            'assets/branding/noe-app-icon-obsidian.png',
            width: 64,
            height: 64,
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Welcome to Noe',
          style: NoeTypography.screenTitle(color: dark.textPrimary),
        ),
        const SizedBox(height: 8),
        Text(
          '100% offline-first automatic expense tracker built exclusively for Android. Promo and OTP notifications are dropped directly in Kotlin RAM without ever touching disk.',
          style: NoeTypography.body(color: dark.textSecondary, size: 14),
        ),
      ],
    );
  }
}

final class OnboardingPermissionsStep extends StatelessWidget {
  const OnboardingPermissionsStep({
    super.key,
    required this.health,
    required this.onOpenTarget,
    required this.onOpenGuide,
  });

  final ListenerHealthModel? health;
  final ValueChanged<String> onOpenTarget;
  final VoidCallback onOpenGuide;

  @override
  Widget build(BuildContext context) {
    final dark = context.noeTokens.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Android Sideload Permissions',
          style: NoeTypography.screenTitle(color: dark.textPrimary),
        ),
        const SizedBox(height: 6),
        Text(
          'Enable these 3 settings so the native Kotlin listener stays active in the background with minimal battery impact.',
          style: NoeTypography.body(color: dark.textSecondary),
        ),
        const SizedBox(height: 16),
        _permTile(
          context,
          '1. Restricted Settings (Android 13–15+)',
          'Allow restricted settings in Noe App Info.',
          health?.permissionGranted ?? false,
          'app_details',
        ),
        const SizedBox(height: 10),
        _permTile(
          context,
          '2. Notification Access',
          'Grant notification access specifically for Noe.',
          health?.serviceConnected ?? false,
          'notification_listener',
        ),
        const SizedBox(height: 10),
        _permTile(
          context,
          '3. Battery Unrestricted',
          'Exclude Noe from OEM battery optimization.',
          health?.batteryUnrestricted ?? false,
          'battery',
        ),
        const SizedBox(height: 12),
        NoePillButton(
          label: 'Open Restricted Settings Guide',
          expanded: true,
          backgroundColor: dark.bgCardSubtle,
          foregroundColor: dark.textPrimary,
          borderColor: dark.borderSubtle,
          onPressed: onOpenGuide,
        ),
      ],
    );
  }

  Widget _permTile(
    BuildContext context,
    String title,
    String desc,
    bool granted,
    String target,
  ) {
    final dark = context.noeTokens.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark.bgElevated,
        borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
        border: Border.all(color: dark.borderSubtle),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: NoeTypography.listTitle(color: dark.textPrimary, size: 13)),
                const SizedBox(height: 2),
                Text(desc, style: NoeTypography.caption(color: dark.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          NoeStatusBadge(
            label: granted ? 'Active' : 'Open',
            tone: granted ? NoeBadgeTone.active : NoeBadgeTone.pending,
          ),
          const SizedBox(width: 4),
          NoeIconButton(
            icon: Icons.open_in_new_rounded,
            tooltip: 'Open settings for $title',
            backgroundColor: dark.bgCardSubtle,
            onPressed: () => onOpenTarget(target),
          ),
        ],
      ),
    );
  }
}

final class OnboardingSourcesStep extends StatelessWidget {
  const OnboardingSourcesStep({
    super.key,
    required this.sources,
    required this.selectedIds,
    required this.aliasesController,
    required this.onToggleSource,
  });

  final List<NotificationSourceModel> sources;
  final Set<String> selectedIds;
  final TextEditingController aliasesController;
  final void Function(String id, bool checked) onToggleSource;

  @override
  Widget build(BuildContext context) {
    final dark = context.noeTokens.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Sources & Owner Aliases',
          style: NoeTypography.screenTitle(color: dark.textPrimary),
        ),
        const SizedBox(height: 6),
        Text(
          'Select banks or e-wallets to monitor and add your own account names to auto-detect self-transfers.',
          style: NoeTypography.body(color: dark.textSecondary),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: aliasesController,
          style: NoeTypography.body(color: dark.textPrimary, size: 13),
          decoration: noeDarkInputDecoration(
            context,
            labelText: 'Owner Name Aliases (comma-separated)',
            hintText: 'Jimmy, Own Account',
          ),
        ),
        const SizedBox(height: 14),
        ...sources.map((src) {
          return Material(
            type: MaterialType.transparency,
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                src.appLabel,
                style: NoeTypography.listTitle(color: dark.textPrimary, size: 13),
              ),
              subtitle: Text(
                src.packageName,
                style: NoeTypography.mono(color: dark.textMuted, size: 10),
              ),
              value: selectedIds.contains(src.id),
              onChanged: (v) => onToggleSource(src.id, v ?? false),
            ),
          );
        }),
      ],
    );
  }
}
