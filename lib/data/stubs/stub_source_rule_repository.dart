import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/stubs/stub_datastore.dart';
import 'package:noe/domain/entities/account_models.dart';
import 'package:noe/domain/entities/transaction_models.dart';
import 'package:noe/domain/repositories/settings_and_rules_repository.dart';
import 'package:noe/domain/usecases/test_parser_rule_usecase.dart';

/// Stub Notification Sources & Parser Rules with regex validation (<= 256 chars).
final class StubSourceRuleRepository implements SourceRuleRepository {
  StubSourceRuleRepository(this._store);

  final StubDatastore _store;
  static const TestParserRuleUseCase _validator = TestParserRuleUseCase();

  @override
  Future<ApiResult<List<NotificationSourceModel>>> fetchSources() async {
    return ApiResult.ok(List<NotificationSourceModel>.of(_store.sources));
  }

  @override
  Future<ApiResult<NotificationSourceModel>> toggleSource({
    required String sourceId,
    required bool isEnabled,
  }) async {
    final idx = _store.sources.indexWhere((s) => s.id == sourceId);
    if (idx < 0) {
      return ApiResult.fail(message: 'Source not found.', code: 'SOURCE_NOT_FOUND');
    }
    final updated = _store.sources[idx].copyWith(
      isEnabled: isEnabled,
      updatedAt: DateTime.now(),
    );
    _store.sources[idx] = updated;
    return ApiResult.ok(
      updated,
      message: '${updated.appLabel} ${isEnabled ? 'enabled' : 'disabled'} • snapshot synced.',
    );
  }

  @override
  Future<ApiResult<List<ParserRuleModel>>> fetchParserRules() async {
    final list = List<ParserRuleModel>.of(_store.parserRules)
      ..sort((a, b) => a.priority.compareTo(b.priority));
    return ApiResult.ok(list);
  }

  @override
  Future<ApiResult<ParserRuleModel>> saveParserRule(ParserRuleModel rule) async {
    if (rule.ruleName.trim().length < 2) {
      return ApiResult.fail(message: 'Rule name must be at least 2 characters.', code: 'INVALID_RULE_NAME');
    }
    if (rule.matchBodyPattern.trim().isEmpty) {
      return ApiResult.fail(message: 'Match Body Pattern is required.', code: 'EMPTY_BODY_PATTERN');
    }
    for (final p in <String?>[
      rule.matchTitlePattern,
      rule.matchBodyPattern,
      rule.amountRegex,
      rule.currencyRegex,
      rule.merchantRegex,
      rule.pocketRegex,
    ]) {
      final err = _validator.validatePattern(p);
      if (err != null) return ApiResult.fail(message: err, code: 'INVALID_REGEX');
    }
    final idx = _store.parserRules.indexWhere((r) => r.id == rule.id);
    if (idx >= 0) {
      _store.parserRules[idx] = rule;
      return ApiResult.ok(rule, message: 'Parser rule updated & snapshot synced.');
    }
    final created = ParserRuleModel(
      id: rule.id.isEmpty ? _store.nextId('rule') : rule.id,
      sourceId: rule.sourceId,
      targetAccountId: rule.targetAccountId,
      ruleName: rule.ruleName.trim(),
      direction: rule.direction,
      matchTitlePattern: rule.matchTitlePattern,
      matchBodyPattern: rule.matchBodyPattern.trim(),
      amountRegex: rule.amountRegex,
      currencyRegex: rule.currencyRegex,
      merchantRegex: rule.merchantRegex,
      pocketRegex: rule.pocketRegex,
      priority: rule.priority,
      isActive: rule.isActive,
      isCustom: true,
      updatedAt: DateTime.now(),
    );
    _store.parserRules.add(created);
    return ApiResult.ok(created, message: 'Custom parser rule saved & snapshot synced.');
  }

  @override
  Future<ApiResult<void>> deleteParserRule(String ruleId) async {
    _store.parserRules.removeWhere((r) => r.id == ruleId);
    return ApiResult.ok(null, message: 'Parser rule deleted & snapshot updated.');
  }
}
