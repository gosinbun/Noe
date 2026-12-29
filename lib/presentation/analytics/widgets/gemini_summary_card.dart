import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/presentation/analytics/widgets/gemini_summary_body.dart';
import 'package:noe/presentation/providers/analytics_controller.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Auto 00:00 Daily AI Recap card placed below charts with a subtle bottom manual trigger.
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
    final isReady = aiState is UiData<AiSummaryModel>;
    final isLoading = aiState is UiLoading<AiSummaryModel>;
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
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: dark.bgCardSubtle,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 17,
                  color: tokens.semantic.netPositiveDark,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Daily AI Recap',
                      style: NoeTypography.listTitle(color: dark.textPrimary),
                    ),
                    Text(
                      'Auto-runs at 00:00 if spending or income exists',
                      style: NoeTypography.caption(color: dark.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              NoeStatusBadge(
                label: isReady ? 'Auto 00:00' : 'Standby',
                tone: isReady ? NoeBadgeTone.active : NoeBadgeTone.info,
              ),
            ],
          ),
          const SizedBox(height: 12),
          GeminiSummaryBody(state: aiState, onRetry: _trigger),
          if (_showPayload) ...<Widget>[
            const SizedBox(height: 12),
            GeminiPayloadInspector(
              prettyJson: prettyJson,
              isLoading: isLoading,
              onSimulateRateLimit: () => _trigger(simulateRateLimit: true),
            ),
          ],
          const SizedBox(height: 12),
          Divider(height: 1, color: dark.borderSubtle),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              TextButton.icon(
                onPressed: () => setState(() => _showPayload = !_showPayload),
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, NoeSpacing.minTouchTarget),
                  foregroundColor: dark.textMuted,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                icon: Icon(
                  _showPayload ? Icons.code_off_rounded : Icons.data_object_rounded,
                  size: 15,
                ),
                label: Text(
                  _showPayload ? 'Hide JSON' : 'Zero-PII JSON',
                  style: NoeTypography.caption(
                    color: dark.textMuted,
                    size: 11,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: TextButton.icon(
                  onPressed: isLoading ? null : () => _trigger(),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, NoeSpacing.minTouchTarget),
                    backgroundColor: dark.bgCardSubtle,
                    foregroundColor: dark.textSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: StadiumBorder(
                      side: BorderSide(color: dark.borderSubtle),
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 15),
                  label: Text(
                    isLoading ? 'Summarizing...' : 'Summarize now',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NoeTypography.caption(
                      color: dark.textBodySoft,
                      size: 12,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
