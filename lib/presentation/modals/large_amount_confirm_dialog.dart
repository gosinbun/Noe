import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/presentation/modals/confirm_dialog_summary.dart';
import 'package:noe/presentation/providers/app_mutations_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Confirmation dialog for large expenses & offline FX transactions.
final class LargeAmountConfirmDialog extends ConsumerStatefulWidget {
  const LargeAmountConfirmDialog({
    super.key,
    required this.transaction,
    required this.snapshot,
    required this.onEditRequested,
  });

  final TransactionModel transaction;
  final NoeAppSnapshot snapshot;
  final VoidCallback onEditRequested;

  @override
  ConsumerState<LargeAmountConfirmDialog> createState() =>
      _LargeAmountConfirmDialogState();
}

class _LargeAmountConfirmDialogState
    extends ConsumerState<LargeAmountConfirmDialog> {
  late final TextEditingController _idrController;
  bool _submitting = false;

  bool get _needsManualIdr =>
      widget.transaction.isForeignCurrency &&
      widget.transaction.amountIdr == null;

  int? get _parsedInputIdr {
    final digits = _idrController.text.replaceAll(RegExp(r'[^\d]'), '');
    final val = int.tryParse(digits);
    return (val != null && val > 0) ? val : null;
  }

  bool get _canConfirm => !_submitting && (!_needsManualIdr || _parsedInputIdr != null);

  @override
  void initState() {
    super.initState();
    final initial = widget.transaction.amountIdr;
    _idrController = TextEditingController(text: initial != null ? '$initial' : '');
  }

  @override
  void dispose() {
    _idrController.dispose();
    super.dispose();
  }

  Future<void> _confirmAs(TransactionType targetType) async {
    if (!_canConfirm) return;
    setState(() => _submitting = true);
    final res = await ref.read(appMutationsProvider).confirmPending(
      transactionId: widget.transaction.id,
      targetType: targetType,
      resolvedAmountIdr: _needsManualIdr ? _parsedInputIdr : null,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (res.success) {
      Navigator.of(context).pop();
      showNoeFeedback(context, res.message);
    } else {
      showNoeFeedback(context, res.message, isError: true);
    }
  }

  Future<void> _reject() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    final res = await ref
        .read(appMutationsProvider)
        .rejectPending(widget.transaction.id);
    if (!mounted) return;
    Navigator.of(context).pop();
    showNoeFeedback(context, res.message);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final tx = widget.transaction;
    final accName = widget.snapshot.accountById(tx.accountId)?.name ?? 'Account';
    final fxLabel = tx.isForeignCurrency && tx.originalAmountMinor != null
        ? CurrencyFormatter.formatForeignAmount(
            tx.currencyCode,
            tx.originalAmountMinor ?? 0,
          )
        : null;
    final subtitle = fxLabel != null
        ? 'Detected $fxLabel — confirm final IDR amount'
        : 'Exceeds ${CurrencyFormatter.formatIdr(widget.snapshot.settings.largeAmountThresholdIdr)} threshold';

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      backgroundColor: dark.bgDialog,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NoeRadii.dialog),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: tokens.semantic.warningSurfaceDark,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.priority_high_rounded,
                      color: tokens.semantic.confirmHighlight,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          tx.isForeignCurrency
                              ? 'Confirm FX Transaction'
                              : 'Confirm Large Expense',
                          style: NoeTypography.sectionTitle(color: dark.textPrimary),
                        ),
                        Text(
                          subtitle,
                          style: NoeTypography.caption(color: dark.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  NoeIconButton(
                    icon: Icons.close_rounded,
                    tooltip: 'Close dialog',
                    backgroundColor: dark.transparent,
                    borderColor: dark.transparent,
                    iconColor: dark.textSecondary,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ConfirmDialogSummaryCard(
                transaction: tx,
                accountName: accName,
                fxLabel: fxLabel,
              ),
              if (_needsManualIdr) ...<Widget>[
                const SizedBox(height: 14),
                Text(
                  'Final IDR Amount (Required to Confirm)',
                  style: NoeTypography.caption(
                    color: dark.textSecondary,
                    size: 12,
                    weight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _idrController,
                  keyboardType: TextInputType.number,
                  style: NoeTypography.listAmount(color: dark.textPrimary),
                  decoration: noeDarkInputDecoration(
                    context,
                    hintText: 'e.g. 164000',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
              const SizedBox(height: 16),
              NoePillButton(
                label: 'Confirm as Expense',
                expanded: true,
                backgroundColor: tokens.lightSheet.bgSurface,
                foregroundColor: tokens.lightSheet.textPrimary,
                onPressed: _canConfirm ? () => _confirmAs(TransactionType.expense) : null,
              ),
              const SizedBox(height: 8),
              NoePillButton(
                label: 'Convert to Self-Transfer',
                expanded: true,
                backgroundColor: dark.bgCardSubtle,
                foregroundColor: dark.textPrimary,
                borderColor: dark.borderSubtle,
                onPressed: _canConfirm ? () => _confirmAs(TransactionType.transfer) : null,
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: NoePillButton(
                      label: 'Edit Details',
                      expanded: true,
                      backgroundColor: dark.bgCardSubtle,
                      foregroundColor: dark.textSecondary,
                      onPressed: () {
                        Navigator.of(context).pop();
                        widget.onEditRequested();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: NoePillButton(
                      label: 'Reject / Promo',
                      expanded: true,
                      backgroundColor: tokens.semantic.errorSurfaceDark,
                      foregroundColor: tokens.semantic.errorTextDark,
                      borderColor: tokens.semantic.errorBorderDark,
                      onPressed: _submitting ? null : _reject,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
