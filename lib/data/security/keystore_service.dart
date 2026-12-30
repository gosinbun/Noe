import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Exclusive Android Keystore wrapper for Gemini API Key (`RULES.md §5.1`).
/// API Key is NEVER stored in SQLite, SharedPreferences, or `.env`.
abstract interface class KeystoreService {
  Future<String?> readGeminiApiKey();
  Future<void> writeGeminiApiKey(String apiKey);
  Future<void> deleteGeminiApiKey();
  Future<bool> hasGeminiApiKey();
}

final class AndroidKeystoreService implements KeystoreService {
  AndroidKeystoreService({FlutterSecureStorage? storage})
    : _storage = storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: true),
          );

  static const String _geminiKeyName = 'noe_gemini_api_key';
  final FlutterSecureStorage _storage;

  @override
  Future<String?> readGeminiApiKey() async {
    try {
      final value = await _storage.read(key: _geminiKeyName);
      final trimmed = value?.trim();
      return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<void> writeGeminiApiKey(String apiKey) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) {
      await deleteGeminiApiKey();
      return;
    }
    await _storage.write(key: _geminiKeyName, value: trimmed);
  }

  @override
  Future<void> deleteGeminiApiKey() async {
    try {
      await _storage.delete(key: _geminiKeyName);
    } on PlatformException {
      // Safe no-op if already absent
    } on MissingPluginException {
      // Safe no-op in non-Android test runners
    }
  }

  @override
  Future<bool> hasGeminiApiKey() async {
    final value = await readGeminiApiKey();
    return value != null && value.isNotEmpty;
  }
}
