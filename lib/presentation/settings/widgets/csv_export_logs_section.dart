import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Export history list (`csv_export_logs`) for `SettingsCsvTab`.
final class CsvExportLogsSection extends StatelessWidget {
  const CsvExportLogsSection({
    super.key,
    required this.logs,
    required this.outdated,
  });

  final List<CsvExportLogModel> logs;
  final CsvOutdatedStatus outdated;

  @override
  Widget build(BuildContext context) {
    final dark = context.noeTokens.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'Export History',
          style: NoeTypography.listTitle(color: dark.textPrimary),
        ),
        const SizedBox(height: 10),
        if (logs.isEmpty)
          const NoeEmptyStateCard(
            icon: Icons.table_view_rounded,
            title: 'No CSV exports yet',
            subtitle: 'Yearly archives and manual date-range exports appear here.',
          )
        else
          ...List<Widget>.generate(logs.length, (i) {
            final log = logs[i];
            final isSynced = (i == 0 && !outdated.isOutdated) || i > 0;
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
                          log.fileName,
                          style: NoeTypography.mono(color: dark.textPrimary, size: 12),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${log.rowCount} rows • ${log.deliveryMethod == CsvDeliveryMethod.saf ? 'SAF' : 'Share Sheet'} • ${CurrencyFormatter.formatShortDate(log.exportedAt)}',
                          style: NoeTypography.caption(
                            color: dark.textSecondary,
                            tabular: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  NoeStatusBadge(
                    label: isSynced ? 'Synced' : 'Outdated',
                    tone: isSynced ? NoeBadgeTone.active : NoeBadgeTone.pending,
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
