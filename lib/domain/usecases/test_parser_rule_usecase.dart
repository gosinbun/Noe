import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/entities/transaction_models.dart';

/// Pure in-memory Rule Tester evaluator (FR-08, zero DB writes).
final class TestParserRuleUseCase {
  const TestParserRuleUseCase();

  static const int maxPatternLength = 256;

  String? validatePattern(String? pattern) {
    if (pattern == null || pattern.trim().isEmpty) return null;
    if (pattern.length > maxPatternLength) {
      return 'Regex pattern cannot exceed $maxPatternLength characters.';
    }
    try {
      RegExp(pattern, caseSensitive: false);
      return null;
    } on FormatException {
      return 'Invalid regex syntax.';
    }
  }

  ParserTestResult execute({
    required String sourceId,
    required String titleText,
    required String bodyText,
    required List<ParserRuleModel> allRules,
    required List<AccountModel> groupAccounts,
    required int largeAmountThresholdIdr,
  }) {
    final sorted = allRules
        .where((r) => r.isActive && r.sourceId == sourceId)
        .toList()
      ..sort((a, b) => a.priority.compareTo(b.priority));

    for (final rule in sorted) {
      if (!_matchesRule(rule, titleText, bodyText)) continue;
      if (rule.direction == RuleDirection.ignorePromo) {
        return ParserTestResult(
          outcome: ParserTestOutcome.ignoredPromo,
          matchedRuleName: rule.ruleName,
          direction: rule.direction,
          triggersLargeConfirm: false,
          summaryMessage:
              'Dropped in Kotlin RAM (rule: ${rule.ruleName}). Zero DB writes.',
        );
      }
      return _extractFromMatchedRule(
        rule: rule,
        bodyText: bodyText,
        groupAccounts: groupAccounts,
        threshold: largeAmountThresholdIdr,
      );
    }

    return const ParserTestResult(
      outcome: ParserTestOutcome.parseFailed,
      triggersLargeConfirm: false,
      summaryMessage:
          'No active rule matched — queued as Failed Parse (parse_failed).',
    );
  }

  bool _matchesRule(ParserRuleModel rule, String title, String body) {
    final titlePat = rule.matchTitlePattern;
    if (titlePat != null && titlePat.trim().isNotEmpty) {
      final titleRe = _safeRegExp(titlePat);
      if (titleRe == null || !titleRe.hasMatch(title)) return false;
    }
    final bodyRe = _safeRegExp(rule.matchBodyPattern);
    return bodyRe != null && bodyRe.hasMatch(body);
  }

  ParserTestResult _extractFromMatchedRule({
    required ParserRuleModel rule,
    required String bodyText,
    required List<AccountModel> groupAccounts,
    required int threshold,
  }) {
    final fxMatch = _matchFx(rule.currencyRegex, bodyText);
    final idrAmount = _matchIdr(rule.amountRegex, bodyText);
    final pocketName = _matchPocket(rule.pocketRegex, bodyText, groupAccounts);

    if (fxMatch != null) {
      return ParserTestResult(
        outcome: ParserTestOutcome.parsed,
        matchedRuleName: rule.ruleName,
        direction: rule.direction,
        parsedAmountIdr: idrAmount,
        parsedCurrency: fxMatch.$1,
        parsedOriginalMinor: fxMatch.$2,
        detectedPocketName: pocketName,
        triggersLargeConfirm: true,
        summaryMessage: 'Foreign currency detected — queued for Offline FX review.',
      );
    }
    if (idrAmount == null || idrAmount <= 0) {
      return ParserTestResult(
        outcome: ParserTestOutcome.parseFailed,
        matchedRuleName: rule.ruleName,
        direction: rule.direction,
        triggersLargeConfirm: false,
        summaryMessage: 'Matched "${rule.ruleName}" but failed to extract amount.',
      );
    }
    final needsConfirm =
        rule.direction == RuleDirection.expense && idrAmount >= threshold;
    return ParserTestResult(
      outcome: ParserTestOutcome.parsed,
      matchedRuleName: rule.ruleName,
      direction: rule.direction,
      parsedAmountIdr: idrAmount,
      parsedCurrency: 'IDR',
      detectedPocketName: pocketName,
      triggersLargeConfirm: needsConfirm,
      summaryMessage: needsConfirm
          ? 'Parsed successfully — triggers Large Amount Confirmation popup.'
          : 'Parsed successfully — auto-recorded as confirmed.',
    );
  }

  int? _matchIdr(String? regex, String body) {
    final pat = (regex != null && regex.trim().isNotEmpty)
        ? regex
        : r'rp\s?([\d.,]+)';
    final match = _safeRegExp(pat)?.firstMatch(body);
    final raw = match != null && match.groupCount >= 1 ? match.group(1) : null;
    if (raw == null) return null;
    final clean = raw.replaceAll(RegExp(r'[^\d]'), '');
    return int.tryParse(clean);
  }

  (String, int)? _matchFx(String? regex, String body) {
    final pat = (regex != null && regex.trim().isNotEmpty)
        ? regex
        : r'\b(USD|SGD|EUR|GBP|JPY|AUD|MYR)\s?([\d.,]+)';
    final match = _safeRegExp(pat)?.firstMatch(body);
    if (match == null || match.groupCount < 2) return null;
    final code = match.group(1)?.toUpperCase();
    final rawVal = match.group(2);
    if (code == null || rawVal == null) return null;
    final parsed = double.tryParse(rawVal.replaceAll(',', '.'));
    if (parsed == null || parsed <= 0) return null;
    final minor = (code == 'JPY' || code == 'KRW')
        ? parsed.round()
        : (parsed * 100).round();
    return (code, minor);
  }

  String _matchPocket(String? regex, String body, List<AccountModel> accounts) {
    final pat = (regex != null && regex.trim().isNotEmpty)
        ? regex
        : r'(?:kantong|pocket)\s+([a-z0-9 ]+)';
    final match = _safeRegExp(pat)?.firstMatch(body);
    final token = match != null && match.groupCount >= 1
        ? match.group(1)?.trim().toLowerCase()
        : null;
    if (token != null && token.isNotEmpty) {
      for (final acc in accounts) {
        final hitsAlias = acc.subAccountAliases
            .any((a) => token.contains(a.toLowerCase()));
        if (hitsAlias || acc.name.toLowerCase().contains(token)) {
          return acc.name;
        }
      }
      return 'Pocket ${token[0].toUpperCase()}${token.substring(1)}';
    }
    return 'Fallback Main Pocket';
  }

  RegExp? _safeRegExp(String pattern) {
    if (pattern.length > maxPatternLength) return null;
    try {
      return RegExp(pattern, caseSensitive: false);
    } on FormatException {
      return null;
    }
  }
}
