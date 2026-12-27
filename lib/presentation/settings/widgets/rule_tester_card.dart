import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/providers/repository_providers.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// In-memory Live Rule Tester card (zero DB writes).
final class RuleTesterCard extends ConsumerStatefulWidget {
  const RuleTesterCard({super.key, required this.snapshot});

  final NoeAppSnapshot snapshot;

  @override
  ConsumerState<RuleTesterCard> createState() => _RuleTesterCardState();
}

class _RuleTesterCardState extends ConsumerState<RuleTesterCard> {
  late String _selectedSourceId;
  final TextEditingController _bodyCtrl = TextEditingController();
  ParserTestResult? _testResult;

  @override
  void initState() {
    super.initState();
    _selectedSourceId = widget.snapshot.sources.isNotEmpty
        ? widget.snapshot.sources.first.id
        : 'src_jago';
  }

  @override
  void dispose() {
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _applySample(String sourceId, String body) {
    setState(() {
      _selectedSourceId = sourceId;
      _bodyCtrl.text = body;
      _testResult = null;
    });
  }

  void _runTester() {
    final text = _bodyCtrl.text.trim();
    if (text.isEmpty) {
      showNoeFeedback(context, 'Paste a notification text first.', isError: true);
      return;
    }
    final src = widget.snapshot.sources
        .where((s) => s.id == _selectedSourceId)
        .firstOrNull;
    final groupAccs = src == null
        ? widget.snapshot.accounts
        : widget.snapshot.accounts
            .where((a) => a.accountGroupId == src.accountGroupId)
            .toList();

    final result = ref.read(testParserRuleUseCaseProvider).execute(
      sourceId: _selectedSourceId,
      titleText: '',
      bodyText: text,
      allRules: widget.snapshot.parserRules,
      groupAccounts: groupAccs,
      largeAmountThresholdIdr: widget.snapshot.settings.largeAmountThresholdIdr,
    );
    setState(() => _testResult = result);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final result = _testResult;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark.bgElevated,
        borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
        border: Border.all(color: dark.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Rule Tester (Paste Notification)',
            style: NoeTypography.listTitle(color: dark.textPrimary),
          ),
          Text(
            'Test notification parsing in memory without touching the transaction database.',
            style: NoeTypography.caption(color: dark.textSecondary),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              NoePillButton(
                label: 'Jago Pocket',
                backgroundColor: dark.bgCardSubtle,
                foregroundColor: tokens.brandForHex('#FDE047').surface,
                onPressed: () => _applySample(
                  'src_jago',
                  'QRIS payment successful Rp 55.000 at FORE COFFEE from Pocket Food',
                ),
              ),
              NoePillButton(
                label: 'Shopee Promo',
                backgroundColor: dark.bgCardSubtle,
                foregroundColor: tokens.brandForHex('#FFA94D').surface,
                onPressed: () => _applySample(
                  'src_shopee',
                  'Flash Sale 12.12! Claim Cashback Voucher Rp 50.000 now!',
                ),
              ),
              NoePillButton(
                label: 'FX USD',
                backgroundColor: dark.bgCardSubtle,
                foregroundColor: tokens.brandForHex('#38B6FF').surface,
                onPressed: () => _applySample(
                  'src_jago',
                  'Debit payment successful USD 9.99 at Spotify',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: widget.snapshot.sources.any((s) => s.id == _selectedSourceId)
                ? _selectedSourceId
                : null,
            dropdownColor: dark.bgElevated,
            style: NoeTypography.body(color: dark.textPrimary, size: 13),
            decoration: noeDarkInputDecoration(
              context,
              labelText: 'Source Package',
              hintText: 'Select source',
            ),
            items: widget.snapshot.sources
                .map(
                  (s) => DropdownMenuItem<String>(
                    value: s.id,
                    child: Text('${s.appLabel} (${s.packageName})', overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => _selectedSourceId = v);
            },
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _bodyCtrl,
            maxLines: 3,
            style: NoeTypography.body(color: dark.textPrimary, size: 13),
            decoration: noeDarkInputDecoration(
              context,
              hintText: 'Paste bank or e-wallet notification text here...',
            ),
          ),
          const SizedBox(height: 10),
          NoePillButton(
            label: 'Run Parser Test',
            expanded: true,
            backgroundColor: tokens.lightSheet.bgSurface,
            foregroundColor: tokens.lightSheet.textPrimary,
            onPressed: _runTester,
          ),
          if (result != null) _buildResultBox(context, result),
        ],
      ),
    );
  }

  Widget _buildResultBox(BuildContext context, ParserTestResult result) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final (heading, color) = switch (result.outcome) {
      ParserTestOutcome.ignoredPromo => (
        'DROPPED IN RAM (PROMO / OTP)',
        tokens.semantic.confirmHighlight,
      ),
      ParserTestOutcome.parsed => (
        'PARSED SUCCESSFULLY',
        tokens.semantic.netPositiveDark,
      ),
      ParserTestOutcome.parseFailed => (
        'PARSE FAILED (parse_failed)',
        tokens.semantic.errorTextDark,
      ),
    };
    final amountInfo = result.parsedCurrency != null &&
            result.parsedCurrency != 'IDR' &&
            result.parsedOriginalMinor != null
        ? CurrencyFormatter.formatForeignAmount(
            result.parsedCurrency ?? 'USD',
            result.parsedOriginalMinor ?? 0,
          )
        : result.parsedAmountIdr != null
            ? CurrencyFormatter.formatIdr(result.parsedAmountIdr ?? 0)
            : null;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 12),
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
            heading,
            style: NoeTypography.caption(color: color, size: 11, weight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            result.summaryMessage,
            style: NoeTypography.caption(color: dark.textBodySoft, size: 12),
          ),
          if (amountInfo != null)
            Text(
              'Amount: $amountInfo • Pocket: ${result.detectedPocketName ?? '-'}',
              style: NoeTypography.caption(
                color: dark.textSecondary,
                size: 12,
                tabular: true,
              ),
            ),
        ],
      ),
    );
  }
}
