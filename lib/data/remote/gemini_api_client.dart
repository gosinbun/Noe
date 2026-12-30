import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:noe/core/config/app_env.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/domain/entities/analytics_export_models.dart';

/// Result returned by `GeminiApiClient` (summary text + estimated token usage).
final class GeminiResponseData {
  const GeminiResponseData({
    required this.summaryMarkdown,
    required this.modelName,
    required this.tokenUsageEstimate,
  });

  final String summaryMarkdown;
  final String modelName;
  final int tokenUsageEstimate;
}

/// REST client for Google AI Studio Gemini API Free Tier (`RULES.md §4.1–4.2 & §5.2`).
/// Accepts ONLY `AnonymizedSummaryPayload` (zero PII, zero hardcoded URLs, 15s timeout).
final class GeminiApiClient {
  GeminiApiClient({http.Client? httpClient})
    : _client = httpClient ?? http.Client();

  final http.Client _client;

  Future<ApiResult<GeminiResponseData>> generateFromAnonymizedPayload({
    required AnonymizedSummaryPayload payload,
    required String apiKey,
  }) async {
    final trimmedKey = apiKey.trim();
    if (trimmedKey.isEmpty) {
      return ApiResult.fail(
        message: 'Gemini API Key is not configured in Android Keystore.',
        code: 'GEMINI_KEY_MISSING',
        detail: 'Open Settings → Security & AI to store your Google AI Studio key.',
      );
    }

    final base = AppEnv.geminiBaseUrl.replaceAll(RegExp(r'/+$'), '');
    final model = AppEnv.geminiModelId;
    final uri = Uri.parse('$base/v1beta/models/$model:generateContent');
    final canonicalJson = jsonEncode(payload.toCanonicalMap());

    final requestBody = <String, Object?>{
      'contents': <Object?>[
        <String, Object?>{
          'parts': <Object?>[
            <String, Object?>{'text': _buildPrompt(canonicalJson)},
          ],
        },
      ],
      'generationConfig': <String, Object?>{
        'temperature': 0.3,
        'maxOutputTokens': 320,
      },
    };

    try {
      final response = await _client
          .post(
            uri,
            headers: <String, String>{
              'Content-Type': 'application/json',
              'x-goog-api-key': trimmedKey,
            },
            body: jsonEncode(requestBody),
          )
          .timeout(const Duration(seconds: AppEnv.httpTimeoutSeconds));

      if (response.statusCode == 429) {
        return ApiResult.fail(
          message: 'Google AI Studio Free Tier temporary quota reached.',
          code: 'GEMINI_RATE_LIMIT_429',
          detail: 'Noe stays 100% functional offline. Try again in 60 seconds or read cached summary.',
        );
      }
      if (response.statusCode == 401 || response.statusCode == 403) {
        return ApiResult.fail(
          message: 'Gemini API Key rejected by Google AI Studio.',
          code: 'GEMINI_AUTH_ERROR',
          detail: 'Verify your API key in Settings → Security & AI.',
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return ApiResult.fail(
          message: 'Gemini API returned an unexpected error (${response.statusCode}).',
          code: 'GEMINI_HTTP_ERROR',
        );
      }

      return _parseResponse(utf8.decode(response.bodyBytes), model);
    } on TimeoutException {
      return ApiResult.fail(
        message: 'Gemini request timed out after ${AppEnv.httpTimeoutSeconds}s.',
        code: 'GEMINI_TIMEOUT',
        detail: 'Check your internet connection and retry.',
      );
    } on SocketException {
      return ApiResult.fail(
        message: 'You appear to be offline.',
        code: 'GEMINI_OFFLINE',
        detail: 'Noe stays 100% functional offline. Connect to generate a fresh AI recap.',
      );
    } on http.ClientException {
      return ApiResult.fail(
        message: 'Network error while contacting Gemini API.',
        code: 'GEMINI_OFFLINE',
        detail: 'Noe stays 100% functional offline. Check connection and try again.',
      );
    } on FormatException {
      return ApiResult.fail(
        message: 'Could not read response from Gemini API.',
        code: 'GEMINI_PARSE_ERROR',
      );
    }
  }

  ApiResult<GeminiResponseData> _parseResponse(String body, String model) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<Object?, Object?>) {
      return ApiResult.fail(
        message: 'Empty response from Gemini API.',
        code: 'GEMINI_PARSE_ERROR',
      );
    }
    final candidates = decoded['candidates'];
    if (candidates is! List<Object?> || candidates.isEmpty) {
      return ApiResult.fail(
        message: 'Gemini returned no summary text.',
        code: 'GEMINI_EMPTY_RESPONSE',
      );
    }
    final first = candidates.first;
    final content = first is Map<Object?, Object?> ? first['content'] : null;
    final parts = content is Map<Object?, Object?> ? content['parts'] : null;
    final buffer = StringBuffer();
    if (parts is List<Object?>) {
      for (final part in parts) {
        if (part is Map<Object?, Object?> && part['text'] is String) {
          buffer.writeln((part['text'] as String).trim());
        }
      }
    }
    final text = buffer.toString().trim();
    if (text.isEmpty) {
      return ApiResult.fail(
        message: 'Gemini returned an empty recap.',
        code: 'GEMINI_EMPTY_RESPONSE',
      );
    }
    final usage = decoded['usageMetadata'];
    final tokens = usage is Map<Object?, Object?>
        ? (usage['totalTokenCount'] as num?)?.toInt() ?? 350
        : 350;
    return ApiResult.ok(
      GeminiResponseData(
        summaryMarkdown: text,
        modelName: model,
        tokenUsageEstimate: tokens,
      ),
      message: 'Gemini AI summary generated & cached locally.',
    );
  }

  String _buildPrompt(String canonicalJson) =>
      'You are Noe, a concise personal finance assistant. '
      'Summarize the following strictly anonymized IDR cashflow JSON in 3 short English bullet points: '
      '(1) Top spending category and share, (2) Net cashflow & comparison vs previous period, '
      '(3) One practical spending observation while keeping internal transfers excluded. '
      'Use plain concise text with "•" bullets and exact Rupiah figures.\n\n$canonicalJson';
}
