import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/presentation/modals/parser_rule_advanced_fields.dart';
import 'package:noe/presentation/providers/app_mutations_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/providers/repository_providers.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Add / Edit Parser Rule modal covering all SCHEMA.md §3.6 fields.
final class ParserRuleFormModal extends ConsumerStatefulWidget {
  const ParserRuleFormModal({super.key, required this.snapshot, this.editRule});

  final NoeAppSnapshot snapshot;
  final ParserRuleModel? editRule;

  @override
  ConsumerState<ParserRuleFormModal> createState() => _ParserRuleFormModalState();
}

class _ParserRuleFormModalState extends ConsumerState<ParserRuleFormModal> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl = TextEditingController(text: widget.editRule?.ruleName ?? '');
  late final TextEditingController _bodyCtrl = TextEditingController(text: widget.editRule?.matchBodyPattern ?? '');
  late final TextEditingController _amountCtrl = TextEditingController(text: widget.editRule?.amountRegex ?? r'rp\s?([\d.,]+)');
  late final TextEditingController _priorityCtrl = TextEditingController(text: '${widget.editRule?.priority ?? 8}');
  late final TextEditingController _titleCtrl = TextEditingController(text: widget.editRule?.matchTitlePattern ?? '');
  late final TextEditingController _currencyCtrl = TextEditingController(text: widget.editRule?.currencyRegex ?? '');
  late final TextEditingController _merchantCtrl = TextEditingController(text: widget.editRule?.merchantRegex ?? '');
  late final TextEditingController _pocketCtrl = TextEditingController(text: widget.editRule?.pocketRegex ?? '');
  late String _sourceId = widget.editRule?.sourceId ??
      (widget.snapshot.sources.isNotEmpty ? widget.snapshot.sources.first.id : 'src_jago');
  late RuleDirection _direction = widget.editRule?.direction ?? RuleDirection.expense;
  late String? _targetAccountId = widget.editRule?.targetAccountId;
  late bool _isActive = widget.editRule?.isActive ?? true;
  bool _submitting = false;

  @override
  void dispose() {
    for (final c in <TextEditingController>[
      _nameCtrl, _bodyCtrl, _amountCtrl, _priorityCtrl,
      _titleCtrl, _currencyCtrl, _merchantCtrl, _pocketCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _opt(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  String? _validateRegex(String? v, {bool required = false}) {
    final trimmed = (v ?? '').trim();
    if (required && trimmed.isEmpty) return 'Pattern is required.';
    return ref.read(testParserRuleUseCaseProvider).validatePattern(trimmed);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _submitting) return;
    setState(() => _submitting = true);
    final rule = ParserRuleModel(
      id: widget.editRule?.id ?? '',
      sourceId: _sourceId,
      targetAccountId: _targetAccountId,
      ruleName: _nameCtrl.text.trim(),
      direction: _direction,
      matchTitlePattern: _opt(_titleCtrl),
      matchBodyPattern: _bodyCtrl.text.trim(),
      amountRegex: _direction == RuleDirection.ignorePromo ? null : _opt(_amountCtrl),
      currencyRegex: _opt(_currencyCtrl),
      merchantRegex: _opt(_merchantCtrl),
      pocketRegex: _opt(_pocketCtrl),
      priority: int.tryParse(_priorityCtrl.text.trim()) ?? 10,
      isActive: _isActive,
      isCustom: widget.editRule?.isCustom ?? true,
      updatedAt: DateTime.now(),
    );
    final res = await ref.read(appMutationsProvider).saveParserRule(rule);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (res.success) {
      Navigator.of(context).pop(true);
      showNoeFeedback(context, res.message);
    } else {
      showNoeFeedback(context, res.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final srcs = widget.snapshot.sources;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      backgroundColor: dark.bgDialog,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NoeRadii.dialog),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        widget.editRule == null ? 'Add Custom Parser Rule' : 'Edit Parser Rule',
                        style: NoeTypography.sectionTitle(color: dark.textPrimary),
                      ),
                    ),
                    NoeIconButton(
                      icon: Icons.close_rounded,
                      tooltip: 'Close rule modal',
                      backgroundColor: dark.transparent,
                      borderColor: dark.transparent,
                      iconColor: dark.textSecondary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameCtrl,
                  style: NoeTypography.body(color: dark.textPrimary, size: 13),
                  decoration: noeDarkInputDecoration(context, labelText: 'Rule Name', hintText: 'e.g. Jago QRIS Updated'),
                  validator: (v) => (v ?? '').trim().length < 2 ? 'Enter at least 2 characters.' : null,
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: srcs.any((s) => s.id == _sourceId) ? _sourceId : (srcs.isNotEmpty ? srcs.first.id : null),
                  dropdownColor: dark.bgElevated,
                  style: NoeTypography.body(color: dark.textPrimary, size: 13),
                  decoration: noeDarkInputDecoration(context, labelText: 'Source App', hintText: 'Select source'),
                  items: srcs.map((s) => DropdownMenuItem<String>(value: s.id, child: Text(s.appLabel))).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _sourceId = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<RuleDirection>(
                  isExpanded: true,
                  initialValue: _direction,
                  dropdownColor: dark.bgElevated,
                  style: NoeTypography.body(color: dark.textPrimary, size: 13),
                  decoration: noeDarkInputDecoration(context, labelText: 'Transaction Direction', hintText: 'Select direction'),
                  items: const <DropdownMenuItem<RuleDirection>>[
                    DropdownMenuItem(value: RuleDirection.expense, child: Text('Expense')),
                    DropdownMenuItem(value: RuleDirection.transfer, child: Text('Transfer')),
                    DropdownMenuItem(value: RuleDirection.income, child: Text('Income')),
                    DropdownMenuItem(value: RuleDirection.ignorePromo, child: Text('Ignore Promo (RAM)')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _direction = v);
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _bodyCtrl,
                  style: NoeTypography.mono(color: dark.textPrimary, size: 12),
                  decoration: noeDarkInputDecoration(context, labelText: 'Match Body Pattern (Regex)', hintText: r'(qris|payment|debit)'),
                  validator: (v) => _validateRegex(v, required: true),
                ),
                if (_direction != RuleDirection.ignorePromo) ...<Widget>[
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _amountCtrl,
                    style: NoeTypography.mono(color: dark.textPrimary, size: 12),
                    decoration: noeDarkInputDecoration(context, labelText: 'Amount Regex (IDR)', hintText: r'rp\s?([\d.,]+)'),
                    validator: _validateRegex,
                  ),
                ],
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Rule Active', style: NoeTypography.listTitle(color: dark.textPrimary, size: 13)),
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
                ParserRuleAdvancedFields(
                  accounts: widget.snapshot.accounts,
                  targetAccountId: _targetAccountId,
                  onTargetAccountChanged: (v) => setState(() => _targetAccountId = v),
                  priorityController: _priorityCtrl,
                  titleController: _titleCtrl,
                  currencyController: _currencyCtrl,
                  merchantController: _merchantCtrl,
                  pocketController: _pocketCtrl,
                  regexValidator: _validateRegex,
                ),
                const SizedBox(height: 10),
                NoePillButton(
                  label: 'Save & Sync Kotlin Snapshot',
                  expanded: true,
                  backgroundColor: tokens.lightSheet.bgSurface,
                  foregroundColor: tokens.lightSheet.textPrimary,
                  onPressed: _submitting ? null : _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
