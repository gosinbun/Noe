import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/icon_registry.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Add / Edit Category dialog with icon & color pickers (hit targets >= 48dp).
final class CategoryEditorDialog extends StatefulWidget {
  const CategoryEditorDialog({
    super.key,
    this.editCategory,
    required this.onSave,
  });

  final CategoryModel? editCategory;
  final Future<void> Function(String name, String iconKey, String colorHex) onSave;

  @override
  State<CategoryEditorDialog> createState() => _CategoryEditorDialogState();
}

class _CategoryEditorDialogState extends State<CategoryEditorDialog> {
  late final TextEditingController _nameCtrl = TextEditingController(
    text: widget.editCategory?.name ?? '',
  );
  late String _iconKey = widget.editCategory?.iconKey ?? 'tag';
  late String _colorHex = widget.editCategory?.colorHex ?? '#38B6FF';

  static const List<String> _colorChoices = <String>[
    '#FDE047', '#2DF0B5', '#38B6FF', '#FFA94D', '#C09BFF', '#94A3B8',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    return AlertDialog(
      backgroundColor: tokens.dark.bgDialog,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NoeRadii.dialog),
      ),
      title: Text(
        widget.editCategory == null ? 'Add Category' : 'Edit Category',
        style: NoeTypography.sectionTitle(color: tokens.dark.textPrimary),
      ),
      content: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TextField(
              controller: _nameCtrl,
              style: NoeTypography.body(color: tokens.dark.textPrimary),
              decoration: noeDarkInputDecoration(
                context,
                labelText: 'Category Name',
                hintText: 'e.g. Hobbies & Fun',
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Choose Icon',
              style: NoeTypography.caption(color: tokens.dark.textSecondary),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: NoeIconRegistry.selectableCategoryKeys.map((key) {
                final selected = key == _iconKey;
                return InkWell(
                  onTap: () => setState(() => _iconKey = key),
                  borderRadius: BorderRadius.circular(12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: NoeSpacing.minTouchTarget,
                      minHeight: NoeSpacing.minTouchTarget,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: selected
                            ? tokens.lightSheet.bgSurface
                            : tokens.dark.bgCardSubtle,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        NoeIconRegistry.byKey(key),
                        size: 18,
                        color: selected
                            ? tokens.lightSheet.textPrimary
                            : tokens.dark.textSecondary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              children: _colorChoices.map((hex) {
                final selected = hex == _colorHex;
                return InkWell(
                  onTap: () => setState(() => _colorHex = hex),
                  customBorder: const CircleBorder(),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minWidth: NoeSpacing.minTouchTarget,
                      minHeight: NoeSpacing.minTouchTarget,
                    ),
                    child: Center(
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: tokens.categoryColorForHex(hex),
                          shape: BoxShape.circle,
                          border: selected
                              ? Border.all(
                                  color: tokens.dark.textPrimary,
                                  width: 2.5,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        NoePillButton(
          label: 'Save',
          onPressed: () async {
            await widget.onSave(_nameCtrl.text, _iconKey, _colorHex);
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}
