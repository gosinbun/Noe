import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:noe/core/theme/noe_dimensions.dart';
import 'package:noe/core/theme/noe_theme_tokens.dart';
import 'package:noe/core/theme/noe_typography.dart';
import 'package:noe/core/utils/currency_formatter.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/presentation/providers/app_mutations_controller.dart';
import 'package:noe/presentation/providers/noe_app_snapshot.dart';
import 'package:noe/presentation/settings/widgets/csv_export_logs_section.dart';
import 'package:noe/presentation/shared/noe_state_views.dart';
import 'package:noe/presentation/shared/noe_touch_widgets.dart';

/// Settings sub-tab 3: 15-Column CSV Archive (Date Range Picker + SAF + Share Sheet).
final class SettingsCsvTab extends ConsumerStatefulWidget {
  const SettingsCsvTab({super.key, required this.snapshot});

  final NoeAppSnapshot snapshot;

  @override
  ConsumerState<SettingsCsvTab> createState() => _SettingsCsvTabState();
}

class _SettingsCsvTabState extends ConsumerState<SettingsCsvTab> {
  String _scopeChoice = 'yearly_2026';
  DateTimeRange _customRange = DateTimeRange(
    start: DateTime(2026, 12, 1),
    end: DateTime(2026, 12, 22),
  );
  bool _exporting = false;

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      initialDateRange: _customRange,
    );
    if (picked != null && mounted) setState(() => _customRange = picked);
  }

  Future<void> _export(CsvDeliveryMethod method) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    final month = widget.snapshot.selectedMonth;
    final (scope, targetYear, start, end) = switch (_scopeChoice) {
      'yearly_2026' => (
        CsvExportScope.yearlyArchive,
        2026,
        DateTime(2026, 1, 1),
        DateTime(2026, 12, 31, 23, 59, 59),
      ),
      'current_month' => (
        CsvExportScope.manualRange,
        month.year,
        DateTime(month.year, month.month, 1),
        DateTime(month.year, month.month + 1, 0, 23, 59, 59),
      ),
      'custom_range' => (
        CsvExportScope.manualRange,
        _customRange.start.year,
        _customRange.start,
        DateTime(
          _customRange.end.year,
          _customRange.end.month,
          _customRange.end.day,
          23,
          59,
          59,
        ),
      ),
      _ => (
        CsvExportScope.all,
        null,
        DateTime(2020, 1, 1),
        DateTime(2035, 12, 31, 23, 59, 59),
      ),
    };

    final res = await ref.read(appMutationsProvider).exportCsv(
      scope: scope,
      deliveryMethod: method,
      targetYear: targetYear,
      periodStart: start,
      periodEnd: end,
    );
    if (!mounted) return;
    setState(() => _exporting = false);
    showNoeFeedback(context, res.message, isError: !res.success);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.noeTokens;
    final dark = tokens.dark;
    final outdated = widget.snapshot.csvOutdated;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (outdated.isOutdated || outdated.hasYearlyReminder)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: tokens.semantic.warningSurfaceDark,
              borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
              border: Border.all(color: tokens.semantic.warningBorderDark),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.event_note_rounded, color: tokens.semantic.confirmHighlight, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'CSV Archive Needs Update',
                        style: NoeTypography.listTitle(
                          color: tokens.semantic.warningTextDark,
                          size: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${outdated.currentConfirmedRowCount} confirmed transactions changed since the last export. Local SQLite history stays intact.',
                        style: NoeTypography.caption(
                          color: tokens.semantic.warningTextDark,
                          size: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: dark.bgElevated,
            borderRadius: BorderRadius.circular(NoeRadii.surfaceCard),
            border: Border.all(color: dark.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Export & Move to PC',
                style: NoeTypography.listTitle(color: dark.textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                '15-column RFC 4180 CSV + UTF-8 BOM (confirmed records only, Excel-ready).',
                style: NoeTypography.caption(color: dark.textMuted, size: 11),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _scopeChoice,
                dropdownColor: dark.bgElevated,
                style: NoeTypography.body(color: dark.textPrimary, size: 13),
                decoration: noeDarkInputDecoration(
                  context,
                  labelText: 'Data Scope',
                  hintText: 'Choose scope',
                ),
                items: const <DropdownMenuItem<String>>[
                  DropdownMenuItem(value: 'yearly_2026', child: Text('Yearly Archive — 2026')),
                  DropdownMenuItem(value: 'current_month', child: Text('Selected Month')),
                  DropdownMenuItem(value: 'custom_range', child: Text('Custom Date Range')),
                  DropdownMenuItem(value: 'all', child: Text('Full SQLite History')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _scopeChoice = v);
                },
              ),
              if (_scopeChoice == 'custom_range') ...<Widget>[
                const SizedBox(height: 10),
                NoePillButton(
                  label:
                      'Range: ${CurrencyFormatter.formatShortDate(_customRange.start)} – ${CurrencyFormatter.formatShortDate(_customRange.end)}',
                  icon: Icons.date_range_rounded,
                  expanded: true,
                  backgroundColor: dark.bgCardSubtle,
                  foregroundColor: dark.textPrimary,
                  borderColor: dark.borderSubtle,
                  onPressed: _pickRange,
                ),
              ],
              const SizedBox(height: 12),
              NoePillButton(
                label: _exporting ? 'Writing CSV...' : 'Save CSV to Downloads (SAF / USB)',
                icon: Icons.download_rounded,
                expanded: true,
                backgroundColor: tokens.lightSheet.bgSurface,
                foregroundColor: tokens.lightSheet.textPrimary,
                onPressed: _exporting ? null : () => _export(CsvDeliveryMethod.saf),
              ),
              const SizedBox(height: 8),
              NoePillButton(
                label: 'Send to PC via Quick Share / Share Sheet',
                icon: Icons.share_rounded,
                expanded: true,
                backgroundColor: dark.bgCardSubtle,
                foregroundColor: dark.textPrimary,
                borderColor: dark.borderSubtle,
                onPressed: _exporting ? null : () => _export(CsvDeliveryMethod.shareSheet),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        CsvExportLogsSection(logs: widget.snapshot.csvLogs, outdated: outdated),
      ],
    );
  }
}
