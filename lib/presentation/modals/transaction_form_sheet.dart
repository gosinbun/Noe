import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/presentation/modals/transaction_form_sections.dart';
import 'package:noe/presentation/providers/app_mutations_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Modal sheet for Manual Add / Edit / Failed Notification Entry / FX Rate Input.
final class TransactionFormSheet extends ConsumerStatefulWidget {
  const TransactionFormSheet({
    super.key,
    required this.snapshot,
    this.editTransaction,
    this.failedItem,
  });

  final NoeAppSnapshot snapshot;
  final TransactionModel? editTransaction;
  final StagingNotificationModel? failedItem;

  @override
  ConsumerState<TransactionFormSheet> createState() => _TransactionFormSheetState();
}

class _TransactionFormSheetState extends ConsumerState<TransactionFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late TransactionType _type;
  late TextEditingController _amountCtrl;
  late TextEditingController _merchantCtrl;
  late TextEditingController _noteCtrl;
  late String _accountId;
  late String _destAccountId;
  String? _categoryId;
  late DateTime _occurredAt;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final edit = widget.editTransaction;
    final fail = widget.failedItem;
    final accs = widget.snapshot.accounts;
    final defAcc = accs.isNotEmpty ? accs.first.id : 'acc_cash';
    final altAcc = accs.length > 1 ? accs[1].id : defAcc;

    _type = edit?.type ?? fail?.parsedType ?? TransactionType.expense;
    final initAmt = edit?.amountIdr ?? fail?.parsedAmountIdr;
    _amountCtrl = TextEditingController(text: initAmt != null ? '$initAmt' : '');
    _merchantCtrl = TextEditingController(text: edit?.merchantName ?? fail?.parsedMerchant ?? '');
    _noteCtrl = TextEditingController(
      text: edit?.note ?? (fail != null ? 'Entered from failed notification' : ''),
    );
    _accountId = edit?.accountId ??
        fail?.matchedAccountId ??
        (accs.any((a) => a.id == 'acc_cash') ? 'acc_cash' : defAcc);
    _destAccountId = edit?.destinationAccountId ?? (defAcc == _accountId ? altAcc : defAcc);
    _occurredAt = edit?.occurredAt ?? fail?.postedAt ?? DateTime.now();
    _categoryId = edit?.categoryId ?? _firstCat(_type);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _merchantCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  String? _firstCat(TransactionType type) {
    if (type == TransactionType.transfer) return null;
    final kind = type == TransactionType.income ? CategoryKind.income : CategoryKind.expense;
    return widget.snapshot.categories
        .where((c) => !c.isArchived && c.kind == kind)
        .firstOrNull
        ?.id;
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_occurredAt),
    );
    if (!mounted) return;
    setState(() {
      _occurredAt = DateTime(
        date.year, date.month, date.day,
        time?.hour ?? _occurredAt.hour, time?.minute ?? _occurredAt.minute,
      );
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _submitting) return;
    final amount = int.tryParse(_amountCtrl.text.replaceAll(RegExp(r'[^\d]'), '')) ?? 0;
    setState(() => _submitting = true);
    final res = await ref.read(appMutationsProvider).saveTransaction(
      existingId: widget.editTransaction?.id,
      failedStagingId: widget.failedItem?.id,
      failedNotificationHash: widget.failedItem?.fingerprintHash,
      type: _type,
      amountIdr: amount,
      merchantName: _merchantCtrl.text,
      accountId: _accountId,
      destinationAccountId: _type == TransactionType.transfer ? _destAccountId : null,
      categoryId: _type == TransactionType.transfer ? null : _categoryId,
      occurredAt: _occurredAt,
      note: _noteCtrl.text,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (res.success) {
      Navigator.of(context).pop(true);
      showNoeFeedback(context, res.message);
    } else {
      showNoeFeedback(context, res.message, isError: true);
    }
  }

  Future<void> _delete() async {
    final editId = widget.editTransaction?.id;
    if (editId == null || _submitting) return;
    setState(() => _submitting = true);
    final res = await ref.read(appMutationsProvider).deleteTransaction(editId);
    if (!mounted) return;
    Navigator.of(context).pop(true);
    showNoeFeedback(context, res.message, isError: !res.success);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final edit = widget.editTransaction;
    final fail = widget.failedItem;
    final title = fail != null
        ? 'Manual Entry (Failed Parse)'
        : edit != null ? 'Transaction Details' : 'Add Manual Transaction';

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(child: Text(title, style: NoeTypography.sectionTitle(color: dark.textPrimary))),
                  NoeIconButton(
                    icon: Icons.close_rounded,
                    tooltip: 'Close transaction form',
                    backgroundColor: dark.transparent,
                    borderColor: dark.transparent,
                    iconColor: dark.textSecondary,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              TransactionFormTopBanners(failedItem: fail, editTransaction: edit),
              const SizedBox(height: 12),
              TransactionTypeSegmentedBar(
                selected: _type,
                onSelect: (next) => setState(() {
                  _type = next;
                  _categoryId = _firstCat(next);
                }),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                style: NoeTypography.listAmount(color: dark.textPrimary),
                decoration: noeDarkInputDecoration(context, labelText: 'Amount IDR (Required)', hintText: 'e.g. 65000'),
                validator: (v) {
                  final n = int.tryParse((v ?? '').replaceAll(RegExp(r'[^\d]'), ''));
                  return (n == null || n <= 0) ? 'Amount must be greater than Rp 0.' : null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _merchantCtrl,
                style: NoeTypography.body(color: dark.textPrimary, size: 14),
                decoration: noeDarkInputDecoration(context, labelText: 'Merchant / Description', hintText: 'e.g. Kopi Kenangan'),
                validator: (v) => (v ?? '').trim().length < 2 ? 'Enter at least 2 characters.' : null,
              ),
              const SizedBox(height: 12),
              TransactionAccountCategoryFields(
                type: _type,
                accounts: widget.snapshot.accounts,
                categories: widget.snapshot.categories,
                accountId: _accountId,
                destAccountId: _destAccountId,
                categoryId: _categoryId,
                onAccountChanged: (v) => setState(() => _accountId = v),
                onDestAccountChanged: (v) => setState(() => _destAccountId = v),
                onCategoryChanged: (v) => setState(() => _categoryId = v),
              ),
              const SizedBox(height: 12),
              NoePillButton(
                label: '${CurrencyFormatter.formatShortDate(_occurredAt)} • ${CurrencyFormatter.formatTime(_occurredAt)} (Change)',
                icon: Icons.schedule_rounded,
                expanded: true,
                backgroundColor: dark.bgCardSubtle,
                foregroundColor: dark.textPrimary,
                borderColor: dark.borderSubtle,
                onPressed: _pickDateTime,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteCtrl,
                style: NoeTypography.body(color: dark.textPrimary, size: 14),
                decoration: noeDarkInputDecoration(context, labelText: 'Note (Optional)', hintText: 'Short note...'),
              ),
              const SizedBox(height: 18),
              TransactionFormFooter(
                isEdit: edit != null,
                submitting: _submitting,
                onDelete: _delete,
                onSubmit: _submit,
              ),
              const NoeKeyboardSpacer(),
            ],
          ),
        ),
      ),
    );
  }
}
