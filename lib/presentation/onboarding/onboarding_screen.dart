import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/presentation/modals/restricted_settings_guide_modal.dart';
import 'package:noe/presentation/onboarding/widgets/onboarding_step_views.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/providers/repository_providers.dart';
import 'package:noe/presentation/shared/noe_responsive_frame.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Screen 6: 3-Step Android Sideload Onboarding.
final class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen>
    with WidgetsBindingObserver {
  int _step = 0;
  final Set<String> _selectedSourceIds = <String>{
    'src_jago', 'src_bca', 'src_mybca', 'src_gopay', 'src_ovo', 'src_shopee',
  };
  final TextEditingController _aliasesCtrl = TextEditingController(
    text: 'Jimmy, Own Account',
  );
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      ref.read(appStateProvider.notifier).reload();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _aliasesCtrl.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    final aliases = _aliasesCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    await ref.read(settingsSecurityRepositoryProvider).completeOnboarding(
      enabledSourceIds: _selectedSourceIds.toList(),
      globalOwnerAliases: aliases,
    );
    await ref.read(appStateProvider.notifier).reload();
    if (!mounted) return;
    setState(() => _saving = false);
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final appState = ref.watch(appStateProvider);
    final bottomPad = MediaQuery.viewPaddingOf(context).bottom;
    final health = appState is UiData<NoeAppSnapshot>
        ? appState.value.listenerHealth
        : null;
    final sources = appState is UiData<NoeAppSnapshot>
        ? appState.value.sources
        : const <NotificationSourceModel>[];

    return Scaffold(
      backgroundColor: dark.bgCanvas,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        top: true,
        bottom: false,
        child: NoeResponsiveFrame(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPad + 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Step ${_step + 1} of 3',
                    style: NoeTypography.caption(
                      color: dark.textSecondary,
                      weight: FontWeight.w700,
                    ),
                  ),
                  TextButton(
                    onPressed: _saving ? null : _finish,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, NoeSpacing.minTouchTarget),
                      foregroundColor: dark.textSecondary,
                    ),
                    child: const Text('Skip for now'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(NoeRadii.chip),
                child: LinearProgressIndicator(
                  value: (_step + 1) / 3,
                  minHeight: 5,
                  backgroundColor: dark.bgCardSubtle,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    tokens.semantic.netPositiveDark,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      switch (_step) {
                        0 => const OnboardingWelcomeStep(),
                        1 => OnboardingPermissionsStep(
                          health: health,
                          onOpenTarget: (target) async {
                            final res = await ref
                                .read(nativeBridgeRepositoryProvider)
                                .openSystemSettings(target);
                            if (context.mounted) showNoeFeedback(context, res.message);
                          },
                          onOpenGuide: () {
                            showDialog<void>(
                              context: context,
                              useRootNavigator: true,
                              builder: (_) => const RestrictedSettingsGuideModal(),
                            );
                          },
                        ),
                        _ => OnboardingSourcesStep(
                          sources: sources,
                          selectedIds: _selectedSourceIds,
                          aliasesController: _aliasesCtrl,
                          onToggleSource: (id, checked) {
                            setState(() {
                              if (checked) {
                                _selectedSourceIds.add(id);
                              } else {
                                _selectedSourceIds.remove(id);
                              }
                            });
                          },
                        ),
                      },
                      const NoeKeyboardSpacer(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  if (_step > 0) ...<Widget>[
                    NoePillButton(
                      label: 'Back',
                      backgroundColor: dark.bgCardSubtle,
                      foregroundColor: dark.textPrimary,
                      onPressed: () => setState(() => _step -= 1),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: NoePillButton(
                      label: _step == 0
                          ? 'Start Setup'
                          : _step == 1
                              ? 'Choose Sources'
                              : (_saving ? 'Saving...' : 'Finish & Open Noe'),
                      expanded: true,
                      backgroundColor: tokens.lightSheet.bgSurface,
                      foregroundColor: tokens.lightSheet.textPrimary,
                      onPressed: _saving
                          ? null
                          : () {
                              if (_step < 2) {
                                setState(() => _step += 1);
                              } else {
                                _finish();
                              }
                            },
                    ),
                  ),
                ],
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
