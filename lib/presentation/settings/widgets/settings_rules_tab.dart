import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/presentation/modals/parser_rule_form_modal.dart';
import 'package:noe/presentation/providers/app_mutations_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/settings/widgets/rule_tester_card.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Settings sub-tab 2: Live Rule Tester + Parser Rules list.
final class SettingsRulesTab extends ConsumerWidget {
  const SettingsRulesTab({super.key, required this.snapshot});

  final NoeAppSnapshot snapshot;

  Future<void> _openRuleForm(
    BuildContext context, {
    ParserRuleModel? edit,
  }) async {
    await showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (_) => ParserRuleFormModal(snapshot: snapshot, editRule: edit),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final rules = snapshot.parserRules;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        RuleTesterCard(snapshot: snapshot),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                'Parser Rules',
                style: NoeTypography.listTitle(color: dark.textPrimary),
              ),
            ),
            NoePillButton(
              label: '+ Add Rule',
              backgroundColor: tokens.lightSheet.bgSurface,
              foregroundColor: tokens.lightSheet.textPrimary,
              onPressed: () => _openRuleForm(context),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (rules.isEmpty)
          const NoeEmptyStateCard(
            icon: Icons.rule_rounded,
            title: 'No parser rules yet',
            subtitle: 'Add custom regex rules to parse bank and e-wallet notifications.',
          )
        else
          ...rules.map((rule) {
            final srcLabel = snapshot.sources
                    .where((s) => s.id == rule.sourceId)
                    .firstOrNull
                    ?.appLabel ??
                rule.sourceId;
            final dirLabel = switch (rule.direction) {
              RuleDirection.expense => 'Expense',
              RuleDirection.transfer => 'Transfer',
              RuleDirection.income => 'Income',
              RuleDirection.ignorePromo => 'Ignore Promo',
            };
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: dark.bgElevated,
                borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
                border: Border.all(color: dark.borderSubtle),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          rule.ruleName,
                          style: NoeTypography.listTitle(color: dark.textPrimary, size: 13),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$srcLabel • $dirLabel • P${rule.priority}',
                          style: NoeTypography.caption(color: dark.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        NoeStatusBadge(
                          label: rule.isActive
                              ? (rule.isCustom ? 'Custom' : 'Active')
                              : 'Paused',
                          tone: rule.isActive
                              ? NoeBadgeTone.active
                              : NoeBadgeTone.pending,
                        ),
                      ],
                    ),
                  ),
                  NoeIconButton(
                    icon: Icons.edit_rounded,
                    tooltip: 'Edit ${rule.ruleName}',
                    backgroundColor: dark.bgCardSubtle,
                    onPressed: () => _openRuleForm(context, edit: rule),
                  ),
                  const SizedBox(width: 6),
                  NoeIconButton(
                    icon: Icons.delete_outline_rounded,
                    tooltip: 'Delete ${rule.ruleName}',
                    backgroundColor: tokens.semantic.errorSurfaceDark,
                    borderColor: tokens.semantic.errorBorderDark,
                    iconColor: tokens.semantic.errorTextDark,
                    onPressed: () async {
                      final res = await ref
                          .read(appMutationsProvider)
                          .deleteParserRule(rule.id);
                      if (context.mounted) {
                        showNoeFeedback(context, res.message, isError: !res.success);
                      }
                    },
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
