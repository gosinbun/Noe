import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';

/// Collapsible "Advanced Regex Settings" section inside `ParserRuleFormModal`.
final class ParserRuleAdvancedFields extends StatelessWidget {
  const ParserRuleAdvancedFields({
    super.key,
    required this.accounts,
    required this.targetAccountId,
    required this.onTargetAccountChanged,
    required this.priorityController,
    required this.titleController,
    required this.currencyController,
    required this.merchantController,
    required this.pocketController,
    required this.regexValidator,
  });

  final List<AccountModel> accounts;
  final String? targetAccountId;
  final ValueChanged<String?> onTargetAccountChanged;
  final TextEditingController priorityController;
  final TextEditingController titleController;
  final TextEditingController currencyController;
  final TextEditingController merchantController;
  final TextEditingController pocketController;
  final String? Function(String?) regexValidator;

  @override
  Widget build(BuildContext context) {
    final dark = context.noeTokens.dark;
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(
        'Advanced Regex Settings',
        style: NoeTypography.caption(
          color: dark.textSecondary,
          size: 12,
          weight: FontWeight.w700,
        ),
      ),
      childrenPadding: const EdgeInsets.only(bottom: 8),
      children: <Widget>[
        TextFormField(
          controller: priorityController,
          keyboardType: TextInputType.number,
          style: NoeTypography.body(color: dark.textPrimary, size: 13),
          decoration: noeDarkInputDecoration(
            context,
            labelText: 'Priority (lower numbers match first)',
            hintText: '10',
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String?>(
          isExpanded: true,
          initialValue: accounts.any((a) => a.id == targetAccountId)
              ? targetAccountId
              : null,
          dropdownColor: dark.bgElevated,
          style: NoeTypography.body(color: dark.textPrimary, size: 13),
          decoration: noeDarkInputDecoration(
            context,
            labelText: 'Target Account (Optional)',
            hintText: 'Institution default',
          ),
          items: <DropdownMenuItem<String?>>[
            const DropdownMenuItem<String?>(
              value: null,
              child: Text('Automatic (Source Default)'),
            ),
            ...accounts.map(
              (a) => DropdownMenuItem<String?>(
                value: a.id,
                child: Text(a.name, overflow: TextOverflow.ellipsis),
              ),
            ),
          ],
          onChanged: onTargetAccountChanged,
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: titleController,
          style: NoeTypography.mono(color: dark.textPrimary, size: 12),
          decoration: noeDarkInputDecoration(
            context,
            labelText: 'Match Title Pattern (Optional)',
            hintText: r'(payment|qris)',
          ),
          validator: regexValidator,
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: currencyController,
          style: NoeTypography.mono(color: dark.textPrimary, size: 12),
          decoration: noeDarkInputDecoration(
            context,
            labelText: 'Foreign Currency Regex (Optional)',
            hintText: r'(USD|SGD|EUR)\s?([\d.,]+)',
          ),
          validator: regexValidator,
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: merchantController,
          style: NoeTypography.mono(color: dark.textPrimary, size: 12),
          decoration: noeDarkInputDecoration(
            context,
            labelText: 'Merchant Regex (Optional)',
            hintText: r'(?:di|at)\s+([^\n]+)',
          ),
          validator: regexValidator,
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: pocketController,
          style: NoeTypography.mono(color: dark.textPrimary, size: 12),
          decoration: noeDarkInputDecoration(
            context,
            labelText: 'Pocket Regex (Optional)',
            hintText: r'(?:kantong|pocket)\s+([a-z0-9 ]+)',
          ),
          validator: regexValidator,
        ),
      ],
    );
  }
}
