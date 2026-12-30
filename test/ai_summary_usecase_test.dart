import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:noe/data/database/noe_database.dart';
import 'package:noe/data/remote/gemini_api_client.dart';
import 'package:noe/data/security/keystore_service.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';
import 'package:noe/domain/usecases/generate_ai_summary_usecase.dart';

final class _MemoryKeystore implements KeystoreService {
  String? key;

  @override
  Future<void> deleteGeminiApiKey() async => key = null;

  @override
  Future<bool> hasGeminiApiKey() async => (key ?? '').isNotEmpty;

  @override
  Future<String?> readGeminiApiKey() async => key;

  @override
  Future<void> writeGeminiApiKey(String apiKey) async => key = apiKey;
}

void main() {
  late NoeDatabase db;
  late _MemoryKeystore keystore;

  setUp(() async {
    db = NoeDatabase.forTesting(NativeDatabase.memory());
    keystore = _MemoryKeystore();
    await db.select(db.appSettingsTable).get();
  });

  tearDown(() async => db.close());

  const payload = AnonymizedSummaryPayload(
    period: '2026-12',
    periodType: AiPeriodType.monthly,
    expenseIdr: 1445500,
    incomeIdr: 12500000,
    netCashflowIdr: 11054500,
    internalTransfersExcludedIdr: 2000000,
    expenseTransactionCount: 8,
    expenseChangePctVsPrevPeriod: null,
    expenseByCategoryIdr: <String, int>{
      'Transport': 340500,
      'Food & Drink': 262000,
      'Bills & Subscriptions': 465000,
    },
  );

  test('canonical map is 100% zero-PII and deterministically sorted', () {
    final map = payload.toCanonicalMap();
    final jsonText = jsonEncode(map);
    expect(map['pii_included'], isFalse);
    expect(jsonText.contains('merchant'), isFalse);
    expect(jsonText.contains('note'), isFalse);
    final cats = (map['expense_by_category_idr'] as Map<String, int>).keys.toList();
    expect(cats, <String>['Bills & Subscriptions', 'Food & Drink', 'Transport']);
  });

  test('cache hit invokes Gemini HTTP client 0 times', () async {
    keystore.key = 'AIza-test-key';
    var calls = 0;
    final mockClient = MockClient((req) async {
      calls += 1;
      expect(req.headers['x-goog-api-key'], 'AIza-test-key');
      return http.Response(
        jsonEncode(<String, Object?>{
          'candidates': <Object?>[
            <String, Object?>{
              'content': <String, Object?>{
                'parts': <Object?>[
                  <String, Object?>{'text': '• Top spending: Bills & Subscriptions.'},
                ],
              },
            },
          ],
          'usageMetadata': <String, Object?>{'totalTokenCount': 280},
        }),
        200,
        headers: const <String, String>{
          'content-type': 'application/json; charset=utf-8',
        },
      );
    });

    final useCase = GenerateAiSummaryUseCase(
      db: db,
      keystore: keystore,
      client: GeminiApiClient(httpClient: mockClient),
    );
    final start = DateTime(2026, 12, 1);
    final end = DateTime(2026, 12, 31, 23, 59);

    final first = await useCase.execute(payload: payload, periodStart: start, periodEnd: end);
    expect(first.success, isTrue);
    expect(calls, 1);

    final second = await useCase.execute(payload: payload, periodStart: start, periodEnd: end);
    expect(second.success, isTrue);
    expect(calls, 1); // 0 extra API calls on cache hit!
  });

  test('handles missing key, offline SocketException, and HTTP 429 cleanly', () async {
    final start = DateTime(2026, 12, 1);
    final end = DateTime(2026, 12, 31);

    final missingRes = await GenerateAiSummaryUseCase(
      db: db,
      keystore: keystore,
      client: GeminiApiClient(httpClient: MockClient((_) async => http.Response('', 200))),
    ).execute(payload: payload, periodStart: start, periodEnd: end);
    expect(missingRes.success, isFalse);
    expect(missingRes.primaryErrorCode, 'GEMINI_KEY_MISSING');

    keystore.key = 'AIza-test-key';
    final offlineRes = await GenerateAiSummaryUseCase(
      db: db,
      keystore: keystore,
      client: GeminiApiClient(
        httpClient: MockClient((_) async => throw const SocketException('No internet')),
      ),
    ).execute(payload: payload, periodStart: start, periodEnd: end);
    expect(offlineRes.success, isFalse);
    expect(offlineRes.primaryErrorCode, 'GEMINI_OFFLINE');

    final rateRes = await GenerateAiSummaryUseCase(
      db: db,
      keystore: keystore,
      client: GeminiApiClient(httpClient: MockClient((_) async => http.Response('{}', 429))),
    ).execute(payload: payload, periodStart: start, periodEnd: end);
    expect(rateRes.success, isFalse);
    expect(rateRes.primaryErrorCode, 'GEMINI_RATE_LIMIT_429');
  });
}
