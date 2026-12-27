import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/repository_providers.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Static Biometric & Device PIN lock screen overlay (BackdropFilter permitted on static overlay).
final class BiometricLockOverlay extends ConsumerStatefulWidget {
  const BiometricLockOverlay({super.key, this.onUnlocked});

  final VoidCallback? onUnlocked;

  @override
  ConsumerState<BiometricLockOverlay> createState() =>
      _BiometricLockOverlayState();
}

class _BiometricLockOverlayState extends ConsumerState<BiometricLockOverlay> {
  bool _authenticating = false;

  Future<void> _unlock() async {
    if (_authenticating) return;
    setState(() => _authenticating = true);
    final res = await ref
        .read(settingsSecurityRepositoryProvider)
        .authenticateOwner();
    if (!mounted) return;
    setState(() => _authenticating = false);
    if (res.success && (res.data ?? false)) {
      ref.read(appLockProvider.notifier).unlock();
      widget.onUnlocked?.call();
      showNoeFeedback(context, res.message);
    } else {
      showNoeFeedback(context, res.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final light = tokens.lightSheet;

    return Positioned.fill(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Material(
          color: dark.lockOverlayBg,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(NoeSpacing.xxl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Column(
                    children: <Widget>[
                      const SizedBox(height: 32),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          'assets/branding/noe-app-icon-obsidian.png',
                          width: 72,
                          height: 72,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Noe is Locked',
                        style: NoeTypography.screenTitle(
                          color: dark.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Verify with Biometrics or your Android device PIN/Pattern to continue.',
                        textAlign: TextAlign.center,
                        style: NoeTypography.body(
                          color: dark.textSecondary,
                          size: 13,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: <Widget>[
                      NoePillButton(
                        label: _authenticating
                            ? 'Verifying...'
                            : 'Unlock with Biometrics / Device PIN',
                        icon: Icons.fingerprint_rounded,
                        expanded: true,
                        backgroundColor: light.bgSurface,
                        foregroundColor: light.textPrimary,
                        onPressed: _authenticating ? null : _unlock,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Follows Android OS security settings (FLAG_SECURE active).',
                        textAlign: TextAlign.center,
                        style: NoeTypography.caption(
                          color: dark.textMuted,
                          size: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
