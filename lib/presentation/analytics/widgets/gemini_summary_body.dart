import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/config/app_env.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Content body (4 UI states) and collapsible zero-PII JSON inspector for `GeminiSummaryCard`.
final class GeminiSummaryBody extends StatelessWidget {
  const GeminiSummaryBody({
    super.key,
    required this.state,
    required this.onRetry,
  });

  final UiState<AiSummaryModel> state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final dark = context.noeTokens.dark;
    return switch (state) {
      UiEmpty<AiSummaryModel>(reason: final reason) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: dark.bgInsetCard,
          borderRadius: BorderRadius.circular(NoeRadii.input),
        ),
        child: Text(
          reason,
          style: NoeTypography.caption(color: dark.textSecondary, size: 12),
        ),
      ),
      UiLoading<AiSummaryModel>() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const NoeShimmerBar(height: 14, width: 180),
          const SizedBox(height: 8),
          const NoeShimmerBar(height: 12),
          const SizedBox(height: 8),
          const NoeShimmerBar(height: 12, width: 220),
          const SizedBox(height: 8),
          Text(
            'Checking activity & preparing daily recap...',
            style: NoeTypography.caption(color: dark.textMuted),
          ),
        ],
      ),
      UiError<AiSummaryModel>(
        errorCode: final code,
        userMessage: final msg,
      ) =>
        NoeErrorStateCard(
          title: code == 'GEMINI_KEY_MISSING'
              ? 'Gemini API Key Missing'
              : 'Free Tier Quota (HTTP 429) / Offline',
          message: msg,
          retryLabel: code == 'GEMINI_KEY_MISSING' ? 'Set API Key' : 'Try Again',
          onRetry: () {
            if (code == 'GEMINI_KEY_MISSING') {
              context.go('/settings?section=security');
            } else {
              onRetry();
            }
          },
        ),
      UiData<AiSummaryModel>(value: final summary) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: dark.bgInsetCard,
          borderRadius: BorderRadius.circular(NoeRadii.input),
          border: Border.all(color: dark.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              summary.summaryMarkdown.replaceAll('**', ''),
              style: NoeTypography.body(color: dark.textBodySoft, size: 13),
            ),
            const SizedBox(height: 8),
            Text(
              '${summary.modelName} • ~${summary.tokenUsageEstimate} tokens • Cached locally',
              style: NoeTypography.caption(
                color: dark.textMuted,
                size: 10,
                tabular: true,
              ),
            ),
          ],
        ),
      ),
    };
  }
}

final class GeminiPayloadInspector extends StatelessWidget {
  const GeminiPayloadInspector({
    super.key,
    required this.prettyJson,
    required this.isLoading,
    required this.onSimulateRateLimit,
  });

  final String prettyJson;
  final bool isLoading;
  final VoidCallback onSimulateRateLimit;

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: dark.bgCodeBlock,
        borderRadius: BorderRadius.circular(NoeRadii.input),
        border: Border.all(color: dark.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'ANONYMIZED AGGREGATE PAYLOAD (ZERO PII)',
                  style: NoeTypography.caption(
                    color: tokens.semantic.netPositiveDark,
                    size: 10,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
              if (AppEnv.appFlavor == 'dev')
                TextButton(
                  onPressed: isLoading ? null : onSimulateRateLimit,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 36),
                    foregroundColor: tokens.semantic.errorTextDark,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('Test 429', style: TextStyle(fontSize: 11)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          SelectableText(
            prettyJson,
            style: NoeTypography.mono(color: dark.textSecondary),
          ),
        ],
      ),
    );
  }
}
