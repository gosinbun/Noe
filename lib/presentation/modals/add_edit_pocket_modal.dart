import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/presentation/providers/app_mutations_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Modal to Add / Edit / Archive (soft-delete) Pockets & Sub-Accounts with `owner_aliases`.
final class AddEditPocketModal extends ConsumerStatefulWidget {
  const AddEditPocketModal({
    super.key,
    required this.snapshot,
    this.initialGroupId,
    this.editAccount,
  });

  final NoeAppSnapshot snapshot;
  final String? initialGroupId;
  final AccountModel? editAccount;

  @override
  ConsumerState<AddEditPocketModal> createState() => _AddEditPocketModalState();
}

class _AddEditPocketModalState extends ConsumerState<AddEditPocketModal> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late String _groupId;
  late TextEditingController _nameCtrl;
  late TextEditingController _subAliasCtrl;
  late TextEditingController _ownerAliasCtrl;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final edit = widget.editAccount;
    final groups = widget.snapshot.accountGroups;
    _groupId = edit?.accountGroupId ??
        widget.initialGroupId ??
        (groups.isNotEmpty ? groups.first.id : 'grp_jago');
    _nameCtrl = TextEditingController(text: edit?.name ?? '');
    _subAliasCtrl = TextEditingController(
      text: edit != null ? edit.subAccountAliases.join(', ') : '',
    );
    _ownerAliasCtrl = TextEditingController(
      text: edit != null ? edit.ownerAliases.join(', ') : '',
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _subAliasCtrl.dispose();
    _ownerAliasCtrl.dispose();
    super.dispose();
  }

  List<String> _parseCsvList(String raw) => raw
      .split(',')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false) || _submitting) return;
    setState(() => _submitting = true);
    final res = await ref.read(appMutationsProvider).saveAccount(
      existingId: widget.editAccount?.id,
      accountGroupId: _groupId,
      name: _nameCtrl.text,
      subAccountAliases: _parseCsvList(_subAliasCtrl.text),
      ownerAliases: _parseCsvList(_ownerAliasCtrl.text),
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

  Future<void> _archive() async {
    final edit = widget.editAccount;
    if (edit == null || _submitting) return;
    setState(() => _submitting = true);
    final res = await ref.read(appMutationsProvider).archiveAccount(edit.id);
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
    final edit = widget.editAccount;
    final groups = widget.snapshot.accountGroups;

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
                        edit == null
                            ? 'Add Pocket / Sub-Account'
                            : 'Edit Pocket / Sub-Account',
                        style: NoeTypography.sectionTitle(
                          color: dark.textPrimary,
                        ),
                      ),
                    ),
                    NoeIconButton(
                      icon: Icons.close_rounded,
                      tooltip: 'Close pocket modal',
                      backgroundColor: dark.transparent,
                      borderColor: dark.transparent,
                      iconColor: dark.textSecondary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: groups.any((g) => g.id == _groupId)
                      ? _groupId
                      : (groups.isNotEmpty ? groups.first.id : null),
                  dropdownColor: dark.bgElevated,
                  style: NoeTypography.body(color: dark.textPrimary, size: 13),
                  decoration: noeDarkInputDecoration(
                    context,
                    labelText: 'Bank / E-Wallet Institution',
                    hintText: 'Select institution',
                  ),
                  items: groups
                      .map(
                        (g) => DropdownMenuItem<String>(
                          value: g.id,
                          child: Text(g.name),
                        ),
                      )
                      .toList(),
                  onChanged: edit != null
                      ? null
                      : (v) {
                          if (v != null) setState(() => _groupId = v);
                        },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameCtrl,
                  style: NoeTypography.body(color: dark.textPrimary, size: 14),
                  decoration: noeDarkInputDecoration(
                    context,
                    labelText: 'Pocket / Account Name',
                    hintText: 'e.g. Jago • Bills Pocket',
                  ),
                  validator: (v) => (v ?? '').trim().length < 2
                      ? 'Enter at least 2 characters.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _subAliasCtrl,
                  style: NoeTypography.body(color: dark.textPrimary, size: 13),
                  decoration: noeDarkInputDecoration(
                    context,
                    labelText: 'Pocket Detection Aliases (comma-separated)',
                    hintText: 'Bills, Electricity, Internet',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _ownerAliasCtrl,
                  style: NoeTypography.body(color: dark.textPrimary, size: 13),
                  decoration: noeDarkInputDecoration(
                    context,
                    labelText: 'Owner Aliases (self-transfer detection)',
                    hintText: 'Jimmy, Jago Account',
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    if (edit != null && !edit.isDefaultInGroup) ...<Widget>[
                      NoePillButton(
                        label: 'Archive',
                        backgroundColor: tokens.semantic.errorSurfaceDark,
                        foregroundColor: tokens.semantic.errorTextDark,
                        borderColor: tokens.semantic.errorBorderDark,
                        onPressed: _submitting ? null : _archive,
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: NoePillButton(
                        label: edit == null ? 'Save Pocket' : 'Save Changes',
                        expanded: true,
                        backgroundColor: tokens.lightSheet.bgSurface,
                        foregroundColor: tokens.lightSheet.textPrimary,
                        onPressed: _submitting ? null : _submit,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
