import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Daftar antrean Gagal Catat (`parse_failed`) dari `noe_staging.db` di Inbox.
final class InboxFailedList extends StatelessWidget {
  const InboxFailedList({
    super.key,
    required this.items,
    required this.onResolveManual,
    required this.onDismiss,
  });

  final List<StagingNotificationModel> items;
  final ValueChanged<StagingNotificationModel> onResolveManual;
  final ValueChanged<StagingNotificationModel> onDismiss;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const NoeEmptyStateCard(
        icon: Icons.auto_awesome_rounded,
        title: 'Zero parser failures',
        subtitle: 'All transaction notifications were recorded automatically.',
      );
    }
    final tokens = context.noeTokens;
    final dark = tokens.dark;

    return Column(
      children: items.map((f) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: dark.bgElevated,
            borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
            border: Border.all(color: tokens.semantic.errorBorderDark),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const NoeStatusBadge(
                    label: 'Failed Parse',
                    tone: NoeBadgeTone.error,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      '${CurrencyFormatter.formatShortDate(f.postedAt)} • ${CurrencyFormatter.formatTime(f.postedAt)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: NoeTypography.caption(
                        color: dark.textSecondary,
                        tabular: true,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${f.appLabel} • ${f.titleMasked}',
                style: NoeTypography.listTitle(color: dark.textPrimary, size: 13),
              ),
              if (f.errorReason != null)
                Text(
                  f.errorReason ?? '',
                  style: NoeTypography.caption(color: dark.textMuted),
                ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: dark.bgCodeBlock,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: dark.borderSubtle),
                ),
                child: Text(
                  f.bodyMasked,
                  style: NoeTypography.mono(color: dark.textSecondary),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: NoePillButton(
                      label: 'Manual Input',
                      expanded: true,
                      backgroundColor: tokens.lightSheet.bgSurface,
                      foregroundColor: tokens.lightSheet.textPrimary,
                      onPressed: () => onResolveManual(f),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: NoePillButton(
                      label: 'Dismiss',
                      expanded: true,
                      backgroundColor: dark.bgCardSubtle,
                      foregroundColor: dark.textSecondary,
                      onPressed: () => onDismiss(f),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
