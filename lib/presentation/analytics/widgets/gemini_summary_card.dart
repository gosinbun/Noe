import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/config/app_env.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/presentation/providers/analytics_controller.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Panel Gemini AI Summarizer dengan 4 state lengkap & bukti JSON kanonis anonim (`DESIGN.md` §4.5).
final class GeminiSummaryCard extends ConsumerStatefulWidget {
  const GeminiSummaryCard({super.key, required this.viewData});

  final AnalyticsViewData viewData;

  @override
  ConsumerState<GeminiSummaryCard> createState() => _GeminiSummaryCardState();
}

class _GeminiSummaryCardState extends ConsumerState<GeminiSummaryCard> {
  bool _showPayload = false;

  Future<void> _trigger({bool simulateRateLimit = false}) async {
    final msg = await ref
        .read(aiSummaryProvider.notifier)
        .generate(simulateRateLimit: simulateRateLimit);
    if (mounted && msg != null) {
      showNoeFeedback(context, msg, isError: simulateRateLimit);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final aiState = ref.watch(aiSummaryProvider);
    final isCached = aiState is UiData<AiSummaryModel>;
    final prettyJson = const JsonEncoder.withIndent(
      '  ',
    ).convert(widget.viewData.payload.toCanonicalMap());

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark.bgElevated,
        borderRadius: BorderRadius.circular(NoeRadii.institutionCard),
        border: Border.all(color: dark.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: dark.bgCardSubtle,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 18,
                  color: tokens.semantic.netPositiveDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Gemini AI Summarizer',
                      style: NoeTypography.listTitle(color: dark.textPrimary),
                    ),
                    Text(
                      'Free Tier • 100% Anonymized Payload',
                      style: NoeTypography.caption(color: dark.textSecondary),
                    ),
                  ],
                ),
              ),
              NoeStatusBadge(
                label: isCached ? 'Local Cache Active' : 'Not Generated',
                tone: isCached ? NoeBadgeTone.active : NoeBadgeTone.info,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              NoePillButton(
                label: 'Generate AI Summary',
                icon: Icons.auto_fix_high_rounded,
                backgroundColor: tokens.lightSheet.bgSurface,
                foregroundColor: tokens.lightSheet.textPrimary,
                onPressed: aiState is UiLoading<AiSummaryModel>
                    ? null
                    : () => _trigger(),
              ),
              NoePillButton(
                label: _showPayload ? 'Hide JSON' : 'Inspect Anon JSON',
                backgroundColor: dark.bgCardSubtle,
                foregroundColor: dark.textSecondary,
                borderColor: dark.borderSubtle,
                onPressed: () => setState(() => _showPayload = !_showPayload),
              ),
              if (AppEnv.appFlavor == 'dev')
                NoePillButton(
                  label: 'Test 429 Error',
                  backgroundColor: tokens.semantic.errorSurfaceDark,
                  foregroundColor: tokens.semantic.errorTextDark,
                  borderColor: tokens.semantic.errorBorderDark,
                  onPressed: aiState is UiLoading<AiSummaryModel>
                      ? null
                      : () => _trigger(simulateRateLimit: true),
                ),
            ],
          ),
          if (_showPayload) ...<Widget>[
            const SizedBox(height: 12),
            Container(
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
                  Text(
                    'ANONYMIZED AGGREGATE PAYLOAD (ZERO PII / ZERO RAW TEXT)',
                    style: NoeTypography.caption(
                      color: tokens.semantic.netPositiveDark,
                      size: 10,
                      weight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    prettyJson,
                    style: NoeTypography.mono(color: dark.textSecondary),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          _buildStateBody(context, aiState),
        ],
      ),
    );
  }

  Widget _buildStateBody(BuildContext context, UiState<AiSummaryModel> state) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    return switch (state) {
      UiEmpty<AiSummaryModel>() => Text(
        'Tap Generate above to build a smart summary from anonymized period stats.',
        style: NoeTypography.caption(color: dark.textMuted, size: 12),
      ),
      UiLoading<AiSummaryModel>() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const NoeShimmerBar(height: 14, width: 200),
          const SizedBox(height: 8),
          const NoeShimmerBar(height: 12),
          const SizedBox(height: 8),
          const NoeShimmerBar(height: 12, width: 240),
          const SizedBox(height: 8),
          Text(
            'Generating summary from anonymized aggregates...',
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
              _trigger();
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
            const SizedBox(height: 10),
            Divider(height: 1, color: dark.borderSubtle),
            const SizedBox(height: 8),
            Text(
              'Model ${summary.modelName} • ~${summary.tokenUsageEstimate} tokens • Hash: ${summary.anonymizedPayloadHash.substring(0, 12)} • Zero PII',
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
