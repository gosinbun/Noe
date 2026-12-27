/// Seluruh enum domain persis sesuai SCHEMA.md §4.1.
enum AccountGroupType { bank, ewallet, cash }

enum CategoryKind { expense, income }

enum TransactionType { expense, transfer, income }

enum TransactionStatus { confirmed, pendingConfirmation, rejected }

enum TransactionSourceType { notification, manual, manualFromFailedParse }

enum RuleDirection { expense, transfer, income, ignorePromo }

enum StagingParseStatus {
  parsedReady,
  parseFailed,
  drained,
  resolvedManual,
  dismissed,
}

enum AiPeriodType { weekly, monthly, yearly }

enum CsvExportScope { yearlyArchive, manualRange, all }

enum CsvDeliveryMethod { saf, shareSheet }

enum ParserTestOutcome { ignoredPromo, parsed, parseFailed }
