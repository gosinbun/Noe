import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/presentation/modals/category_manage_sheet.dart';
import 'package:noe/presentation/providers/app_mutations_controller.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Settings sub-tab 4: Large-amount threshold, owner aliases, categories, Biometrics & Keystore.
final class SettingsSecurityTab extends ConsumerStatefulWidget {
  const SettingsSecurityTab({super.key, required this.snapshot});

  final NoeAppSnapshot snapshot;

  @override
  ConsumerState<SettingsSecurityTab> createState() =>
      _SettingsSecurityTabState();
}

class _SettingsSecurityTabState extends ConsumerState<SettingsSecurityTab> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _thresholdCtrl = TextEditingController(
    text: '${widget.snapshot.settings.largeAmountThresholdIdr}',
  );
  late final TextEditingController _aliasesCtrl = TextEditingController(
    text: widget.snapshot.settings.globalOwnerAliases.join(', '),
  );
  final TextEditingController _apiKeyCtrl = TextEditingController();
  late bool _biometricEnabled = widget.snapshot.settings.biometricLockEnabled;
  bool _saving = false;

  @override
  void dispose() {
    _thresholdCtrl.dispose();
    _aliasesCtrl.dispose();
    _apiKeyCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false) || _saving) return;
    setState(() => _saving = true);
    final threshold =
        int.tryParse(_thresholdCtrl.text.replaceAll(RegExp(r'[^\d]'), '')) ?? 500000;
    final aliases = _aliasesCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final keyText = _apiKeyCtrl.text.trim();
    final res = await ref.read(appMutationsProvider).saveSecurity(
      largeAmountThresholdIdr: threshold,
      biometricLockEnabled: _biometricEnabled,
      globalOwnerAliases: aliases,
      newGeminiApiKey: keyText.isEmpty ? null : keyText,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (res.success) _apiKeyCtrl.clear();
    showNoeFeedback(context, res.message, isError: !res.success);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final hasKey = widget.snapshot.settings.hasGeminiApiKey;

    return Form(
      key: _formKey,
      child: Column(
        children: <Widget>[
          _card(context, <Widget>[
            Text('Large Expense Threshold', style: NoeTypography.listTitle(color: dark.textPrimary)),
            const SizedBox(height: 4),
            Text(
              'Applies to IDR expenses at or above this amount. IDR income and self-transfers auto-confirm.',
              style: NoeTypography.caption(color: dark.textSecondary),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _thresholdCtrl,
              keyboardType: TextInputType.number,
              style: NoeTypography.listAmount(color: dark.textPrimary),
              decoration: noeDarkInputDecoration(context, hintText: '500000'),
              validator: (v) {
                final n = int.tryParse((v ?? '').replaceAll(RegExp(r'[^\d]'), ''));
                return (n == null || n < 50000) ? 'Minimum Rp 50.000.' : null;
              },
            ),
          ]),
          const SizedBox(height: 12),
          _card(context, <Widget>[
            Text('Owner Name Aliases', style: NoeTypography.listTitle(color: dark.textPrimary)),
            const SizedBox(height: 4),
            Text(
              'Helps detect self-transfers between your own accounts instead of expenses.',
              style: NoeTypography.caption(color: dark.textSecondary),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _aliasesCtrl,
              style: NoeTypography.body(color: dark.textPrimary, size: 13),
              decoration: noeDarkInputDecoration(context, hintText: 'Jimmy, Own Account'),
            ),
            const SizedBox(height: 10),
            NoePillButton(
              label: 'Manage Categories (Expense & Income)',
              icon: Icons.category_rounded,
              expanded: true,
              backgroundColor: dark.bgCardSubtle,
              foregroundColor: dark.textPrimary,
              borderColor: dark.borderSubtle,
              onPressed: () {
                showModalBottomSheet<void>(
                  context: context,
                  useRootNavigator: true,
                  isScrollControlled: true,
                  builder: (_) => const CategoryManageSheet(),
                );
              },
            ),
          ]),
          const SizedBox(height: 12),
          _card(context, <Widget>[
            Text('App Lock (Android BiometricPrompt)', style: NoeTypography.listTitle(color: dark.textPrimary)),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('Lock App (Biometrics & Device PIN)', style: NoeTypography.listTitle(color: dark.textPrimary, size: 13)),
              subtitle: Text(
                'Uses Fingerprint, Face Unlock, or Device PIN/Pattern + FLAG_SECURE.',
                style: NoeTypography.caption(color: dark.textSecondary),
              ),
              value: _biometricEnabled,
              onChanged: (v) => setState(() => _biometricEnabled = v),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                NoePillButton(
                  label: 'Test Lock Screen',
                  icon: Icons.lock_outline_rounded,
                  backgroundColor: dark.bgCardSubtle,
                  foregroundColor: dark.textSecondary,
                  onPressed: () {
                    ref.read(appLockProvider.notifier).lockNow();
                    context.go('/home');
                  },
                ),
                NoePillButton(
                  label: 'Open Onboarding Setup',
                  icon: Icons.assistant_navigation,
                  backgroundColor: dark.bgCardSubtle,
                  foregroundColor: dark.textSecondary,
                  onPressed: () => context.push('/onboarding'),
                ),
              ],
            ),
          ]),
          const SizedBox(height: 12),
          _card(context, <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(child: Text('Gemini API Key (Android Keystore)', style: NoeTypography.listTitle(color: dark.textPrimary))),
                NoeStatusBadge(
                  label: hasKey ? 'Saved' : 'Empty',
                  tone: hasKey ? NoeBadgeTone.active : NoeBadgeTone.pending,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Stored encrypted in Android Keystore. Leave empty to keep existing key.',
              style: NoeTypography.caption(color: dark.textMuted),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _apiKeyCtrl,
              obscureText: true,
              style: NoeTypography.body(color: dark.textPrimary, size: 13),
              decoration: noeDarkInputDecoration(
                context,
                hintText: hasKey ? '•••••••••• (saved in Keystore)' : 'Paste Google AI Studio API Key...',
              ),
            ),
          ]),
          const SizedBox(height: 16),
          NoePillButton(
            label: _saving ? 'Saving...' : 'Save Security Settings',
            expanded: true,
            backgroundColor: tokens.lightSheet.bgSurface,
            foregroundColor: tokens.lightSheet.textPrimary,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, List<Widget> children) {
    final dark = context.noeTokens.dark;
    return Material(
      color: dark.bgElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
        side: BorderSide(color: dark.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }
}
