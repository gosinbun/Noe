import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/presentation/providers/repository_providers.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// 3-step Android 13–15+ Sideload Restricted Settings Guide modal.
final class RestrictedSettingsGuideModal extends ConsumerWidget {
  const RestrictedSettingsGuideModal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: dark.bgDialog,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NoeRadii.dialog),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Android Sideload Guide',
                      style: NoeTypography.sectionTitle(color: dark.textPrimary),
                    ),
                  ),
                  NoeIconButton(
                    icon: Icons.close_rounded,
                    tooltip: 'Close guide',
                    backgroundColor: dark.transparent,
                    borderColor: dark.transparent,
                    iconColor: dark.textSecondary,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const _GuideStepCard(
                title: '1. Allow Restricted Settings (Android 13–15+)',
                body:
                    'Open Phone Settings → Apps → Noe → top-right ⋮ menu → Allow restricted settings.',
              ),
              const SizedBox(height: 10),
              const _GuideStepCard(
                title: '2. Enable Notification Access',
                body:
                    'Open Notification Access in Android Settings and turn on the toggle for Noe.',
              ),
              const SizedBox(height: 10),
              const _GuideStepCard(
                title: '3. Set Battery to Unrestricted',
                body:
                    'Set Noe battery usage to Unrestricted so HyperOS, MIUI, ColorOS, or OneUI does not kill the background listener.',
              ),
              const SizedBox(height: 16),
              NoePillButton(
                label: 'Open Android App Info',
                icon: Icons.open_in_new_rounded,
                expanded: true,
                backgroundColor: dark.bgCardSubtle,
                foregroundColor: dark.textPrimary,
                borderColor: dark.borderSubtle,
                onPressed: () async {
                  final res = await ref
                      .read(nativeBridgeRepositoryProvider)
                      .openSystemSettings('app_details');
                  if (context.mounted) showNoeFeedback(context, res.message);
                },
              ),
              const SizedBox(height: 8),
              NoePillButton(
                label: 'Got It',
                expanded: true,
                backgroundColor: tokens.lightSheet.bgSurface,
                foregroundColor: tokens.lightSheet.textPrimary,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _GuideStepCard extends StatelessWidget {
  const _GuideStepCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final dark = context.noeTokens.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: dark.bgCardSubtle,
        borderRadius: BorderRadius.circular(NoeRadii.input),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: NoeTypography.listTitle(color: dark.textPrimary, size: 13)),
          const SizedBox(height: 4),
          Text(body, style: NoeTypography.caption(color: dark.textSecondary, size: 12)),
        ],
      ),
    );
  }
}
