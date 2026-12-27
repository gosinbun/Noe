import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';

/// Source/Destination Account (Transfer) & Category dropdowns for `TransactionFormSheet`.
final class TransactionAccountCategoryFields extends StatelessWidget {
  const TransactionAccountCategoryFields({
    super.key,
    required this.type,
    required this.accounts,
    required this.categories,
    required this.accountId,
    required this.destAccountId,
    required this.categoryId,
    required this.onAccountChanged,
    required this.onDestAccountChanged,
    required this.onCategoryChanged,
  });

  final TransactionType type;
  final List<AccountModel> accounts;
  final List<CategoryModel> categories;
  final String accountId;
  final String destAccountId;
  final String? categoryId;
  final ValueChanged<String> onAccountChanged;
  final ValueChanged<String> onDestAccountChanged;
  final ValueChanged<String?> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final dark = context.noeTokens.dark;
    final kind = type == TransactionType.income
        ? CategoryKind.income
        : CategoryKind.expense;
    final cats = categories.where((c) => !c.isArchived && c.kind == kind).toList();

    return Column(
      children: <Widget>[
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: accounts.any((a) => a.id == accountId)
              ? accountId
              : (accounts.isNotEmpty ? accounts.first.id : null),
          dropdownColor: dark.bgElevated,
          style: NoeTypography.body(color: dark.textPrimary, size: 13),
          decoration: noeDarkInputDecoration(
            context,
            labelText: type == TransactionType.transfer
                ? 'From Account / Pocket'
                : 'Account / Pocket',
            hintText: 'Select account',
          ),
          items: accounts
              .map(
                (a) => DropdownMenuItem<String>(
                  value: a.id,
                  child: Text(a.name, overflow: TextOverflow.ellipsis),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) onAccountChanged(v);
          },
        ),
        const SizedBox(height: 12),
        if (type == TransactionType.transfer)
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: accounts.any((a) => a.id == destAccountId)
                ? destAccountId
                : (accounts.isNotEmpty ? accounts.first.id : null),
            dropdownColor: dark.bgElevated,
            style: NoeTypography.body(color: dark.textPrimary, size: 13),
            decoration: noeDarkInputDecoration(
              context,
              labelText: 'To Account / Pocket',
              hintText: 'Select destination account',
            ),
            items: accounts
                .map(
                  (a) => DropdownMenuItem<String>(
                    value: a.id,
                    child: Text(a.name, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) onDestAccountChanged(v);
            },
          )
        else
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: cats.any((c) => c.id == categoryId)
                ? categoryId
                : (cats.isNotEmpty ? cats.first.id : null),
            dropdownColor: dark.bgElevated,
            style: NoeTypography.body(color: dark.textPrimary, size: 13),
            decoration: noeDarkInputDecoration(
              context,
              labelText: 'Category',
              hintText: 'Select category',
            ),
            items: cats
                .map(
                  (c) => DropdownMenuItem<String>(
                    value: c.id,
                    child: Text(c.name, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: onCategoryChanged,
          ),
      ],
    );
  }
}
