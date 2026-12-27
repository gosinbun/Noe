import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/state/ui_state.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/icon_registry.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/presentation/modals/category_editor_dialog.dart';
import 'package:noe/presentation/providers/app_mutations_controller.dart';
import 'package:noe/presentation/providers/app_state_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Manage Categories sheet protecting the system default `Other` category.
final class CategoryManageSheet extends ConsumerStatefulWidget {
  const CategoryManageSheet({super.key});

  @override
  ConsumerState<CategoryManageSheet> createState() =>
      _CategoryManageSheetState();
}

class _CategoryManageSheetState extends ConsumerState<CategoryManageSheet> {
  CategoryKind _selectedKind = CategoryKind.expense;

  Future<void> _openEditor({CategoryModel? edit}) async {
    await showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (_) => CategoryEditorDialog(
        editCategory: edit,
        onSave: (name, iconKey, colorHex) async {
          final res = await ref.read(appMutationsProvider).saveCategory(
            existingId: edit?.id,
            name: name,
            kind: _selectedKind,
            iconKey: iconKey,
            colorHex: colorHex,
          );
          if (mounted) {
            showNoeFeedback(context, res.message, isError: !res.success);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final appState = ref.watch(appStateProvider);
    final categories = switch (appState) {
      UiData<NoeAppSnapshot>(value: final s) =>
        s.categories.where((c) => !c.isArchived && c.kind == _selectedKind).toList(),
      _ => const <CategoryModel>[],
    };

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Manage Categories',
                    style: NoeTypography.sectionTitle(color: dark.textPrimary),
                  ),
                ),
                NoeIconButton(
                  icon: Icons.close_rounded,
                  tooltip: 'Close category manager',
                  backgroundColor: dark.transparent,
                  borderColor: dark.transparent,
                  iconColor: dark.textSecondary,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                _kindTab(context, CategoryKind.expense, 'Expense'),
                const SizedBox(width: 8),
                _kindTab(context, CategoryKind.income, 'Income'),
              ],
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, idx) {
                  final cat = categories[idx];
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: dark.bgInsetCard,
                      borderRadius: BorderRadius.circular(NoeRadii.input),
                      border: Border.all(color: dark.borderSubtle),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: dark.bgCardSubtle,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            NoeIconRegistry.byKey(cat.iconKey),
                            size: 18,
                            color: tokens.categoryColorForHex(cat.colorHex),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                cat.name,
                                style: NoeTypography.listTitle(color: dark.textPrimary),
                              ),
                              if (cat.isSystemDefault)
                                Text(
                                  'System default (protected)',
                                  style: NoeTypography.caption(color: dark.textMuted),
                                ),
                            ],
                          ),
                        ),
                        NoeIconButton(
                          icon: Icons.edit_rounded,
                          tooltip: 'Edit ${cat.name}',
                          backgroundColor: dark.transparent,
                          borderColor: dark.transparent,
                          iconColor: dark.textSecondary,
                          onPressed: () => _openEditor(edit: cat),
                        ),
                        if (!cat.isSystemDefault)
                          NoeIconButton(
                            icon: Icons.archive_outlined,
                            tooltip: 'Archive ${cat.name}',
                            backgroundColor: dark.transparent,
                            borderColor: dark.transparent,
                            iconColor: tokens.semantic.errorTextDark,
                            onPressed: () async {
                              final res = await ref
                                  .read(appMutationsProvider)
                                  .archiveCategory(cat.id);
                              if (context.mounted) {
                                showNoeFeedback(
                                  context,
                                  res.message,
                                  isError: !res.success,
                                );
                              }
                            },
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            NoePillButton(
              label: '+ Add Category',
              expanded: true,
              backgroundColor: tokens.lightSheet.bgSurface,
              foregroundColor: tokens.lightSheet.textPrimary,
              onPressed: () => _openEditor(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kindTab(BuildContext context, CategoryKind kind, String label) {
    final tokens = context.noeTokens;
    final active = _selectedKind == kind;
    return Expanded(
      child: NoePillButton(
        label: label,
        expanded: true,
        backgroundColor:
            active ? tokens.lightSheet.bgSurface : tokens.dark.bgCardSubtle,
        foregroundColor:
            active ? tokens.lightSheet.textPrimary : tokens.dark.textSecondary,
        onPressed: () => setState(() => _selectedKind = kind),
      ),
    );
  }
}
