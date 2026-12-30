import 'package:drift/drift.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/domain/entities/noe_enums.dart';

/// Pure 15-column RFC 4180 + UTF-8 BOM CSV builder (`confirmed` transactions only).
final class CsvRfc4180Formatter {
  const CsvRfc4180Formatter._();

  static const String csvHeader =
      'id,occurred_date,occurred_time,type,status,amount_idr,currency_code,'
      'original_amount_minor,account_group,account_name,destination_account_name,'
      'category_name,merchant_name,note,source_type';

  static Future<({String content, int rowCount})> buildFromDatabase({
    required NoeDatabase db,
    required CsvExportScope scope,
    required DateTime periodStart,
    required DateTime periodEnd,
  }) async {
    final startMs = periodStart.millisecondsSinceEpoch;
    final endMs = periodEnd.millisecondsSinceEpoch;
    final txRows = await (db.select(db.transactionsTable)
          ..where((t) {
            final confirmed = t.status.equals('confirmed');
            if (scope == CsvExportScope.all) return confirmed;
            return confirmed & t.occurredAt.isBetweenValues(startMs, endMs);
          })
          ..orderBy(<OrderingTerm Function(TransactionsTable)>[
            (t) => OrderingTerm.asc(t.occurredAt),
          ]))
        .get();

    final groups = <String, AccountGroupRow>{
      for (final g in await db.select(db.accountGroupsTable).get()) g.id: g,
    };
    final accounts = <String, AccountRow>{
      for (final a in await db.select(db.accountsTable).get()) a.id: a,
    };
    final categories = <String, CategoryRow>{
      for (final c in await db.select(db.categoriesTable).get()) c.id: c,
    };

    final sb = StringBuffer('\uFEFF$csvHeader\r\n');
    for (final tx in txRows) {
      final dt = DateTime.fromMillisecondsSinceEpoch(tx.occurredAt);
      final dateStr = '${dt.year}-${_pad(dt.month)}-${_pad(dt.day)}';
      final timeStr = '${_pad(dt.hour)}:${_pad(dt.minute)}:${_pad(dt.second)}';
      final acc = accounts[tx.accountId];
      final grp = acc != null ? groups[acc.accountGroupId] : null;
      final dest = tx.destinationAccountId != null
          ? accounts[tx.destinationAccountId]
          : null;
      final cat = tx.categoryId != null ? categories[tx.categoryId] : null;
      final cols = <String>[
        tx.id,
        dateStr,
        timeStr,
        tx.type,
        tx.status,
        (tx.amount ?? 0).toString(),
        tx.currencyCode,
        tx.originalAmountMinor?.toString() ?? '',
        grp?.name ?? '',
        acc?.name ?? tx.accountId,
        dest?.name ?? '',
        cat?.name ?? '',
        tx.merchantName,
        tx.note,
        tx.sourceType,
      ];
      sb.write('${cols.map(escape).join(',')}\r\n');
    }
    return (content: sb.toString(), rowCount: txRows.length);
  }

  static String escape(String value) {
    final needsQuote =
        value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuote) return value;
    return '"${value.replaceAll('"', '""')}"';
  }

  static String fileNameFor(CsvExportScope scope, int? year, DateTime start) {
    final suffix = switch (scope) {
      CsvExportScope.yearlyArchive => 'archive_${year ?? start.year}',
      CsvExportScope.manualRange => '${start.year}_${_pad(start.month)}',
      CsvExportScope.all => 'all_history',
    };
    return 'noe_$suffix.csv';
  }

  static String _pad(int v) => v.toString().padLeft(2, '0');
}
