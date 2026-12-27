import 'package:noe/domain/entities/noe_enums.dart';

/// Representasi Dart untuk `StagingNotificationEntity` dari `noe_staging.db` (SCHEMA.md §4.2).
final class StagingNotificationModel {
  const StagingNotificationModel({
    required this.id,
    required this.sbnKey,
    required this.packageName,
    required this.appLabel,
    required this.titleMasked,
    required this.bodyMasked,
    required this.postedAt,
    required this.fingerprintHash,
    required this.parseStatus,
    this.parsedType,
    this.parsedAmountIdr,
    this.parsedCurrency = 'IDR',
    this.parsedOriginalMinor,
    this.parsedMerchant,
    this.matchedAccountId,
    this.errorReason,
    required this.createdAt,
    this.drainedAt,
    this.resolvedAt,
  });

  final int id;
  final String sbnKey;
  final String packageName;
  final String appLabel;
  final String titleMasked;
  final String bodyMasked;
  final DateTime postedAt;
  final String fingerprintHash;
  final StagingParseStatus parseStatus;
  final TransactionType? parsedType;
  final int? parsedAmountIdr;
  final String? parsedCurrency;
  final int? parsedOriginalMinor;
  final String? parsedMerchant;
  final String? matchedAccountId;
  final String? errorReason;
  final DateTime createdAt;
  final DateTime? drainedAt;
  final DateTime? resolvedAt;
}

/// Kesehatan `NoeNotificationListenerService` sesuai `getListenerHealth` (ARCHITECTURE.md §5.1).
final class ListenerHealthModel {
  const ListenerHealthModel({
    required this.permissionGranted,
    required this.serviceConnected,
    required this.batteryUnrestricted,
    this.lastEventAt,
  });

  final bool permissionGranted;
  final bool serviceConnected;
  final bool batteryUnrestricted;
  final DateTime? lastEventAt;

  bool get isHealthy => permissionGranted && serviceConnected;
}

/// Payload `consumeLaunchIntent` dari klik notifikasi lokal Android (ARCHITECTURE.md §5.1).
final class LaunchIntentModel {
  const LaunchIntentModel({
    this.action,
    this.stagingId,
    this.notificationHash,
  });

  final String? action;
  final int? stagingId;
  final String? notificationHash;

  bool get hasAction {
    final value = action;
    return value != null && value.isNotEmpty;
  }
}

/// Event foreground dari `EventChannel("com.noe.app/staging_events")` (ARCHITECTURE.md §5.2).
final class StagingStreamEvent {
  const StagingStreamEvent({
    required this.eventType,
    this.parseStatus,
    this.stagingId,
    this.packageName,
    this.serviceConnected,
    required this.timestamp,
  });

  final String eventType;
  final StagingParseStatus? parseStatus;
  final int? stagingId;
  final String? packageName;
  final bool? serviceConnected;
  final DateTime timestamp;
}

/// Snapshot seluruh key `app_settings` & status keberadaan Gemini API Key di Keystore.
final class AppSettingsSnapshot {
  const AppSettingsSnapshot({
    required this.largeAmountThresholdIdr,
    required this.biometricLockEnabled,
    required this.globalOwnerAliases,
    required this.onboardingCompleted,
    required this.hasGeminiApiKey,
    this.lastConfirmedLedgerMutatedAt,
    this.lastListenerHealthyAt,
  });

  final int largeAmountThresholdIdr;
  final bool biometricLockEnabled;
  final List<String> globalOwnerAliases;
  final bool onboardingCompleted;
  final bool hasGeminiApiKey;
  final DateTime? lastConfirmedLedgerMutatedAt;
  final DateTime? lastListenerHealthyAt;

  AppSettingsSnapshot copyWith({
    int? largeAmountThresholdIdr,
    bool? biometricLockEnabled,
    List<String>? globalOwnerAliases,
    bool? onboardingCompleted,
    bool? hasGeminiApiKey,
    DateTime? lastConfirmedLedgerMutatedAt,
    DateTime? lastListenerHealthyAt,
  }) {
    return AppSettingsSnapshot(
      largeAmountThresholdIdr:
          largeAmountThresholdIdr ?? this.largeAmountThresholdIdr,
      biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
      globalOwnerAliases: globalOwnerAliases ?? this.globalOwnerAliases,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      hasGeminiApiKey: hasGeminiApiKey ?? this.hasGeminiApiKey,
      lastConfirmedLedgerMutatedAt:
          lastConfirmedLedgerMutatedAt ?? this.lastConfirmedLedgerMutatedAt,
      lastListenerHealthyAt:
          lastListenerHealthyAt ?? this.lastListenerHealthyAt,
    );
  }
}

/// Hasil simulasi in-memory Rule Tester (FR-08, nol tulis DB).
final class ParserTestResult {
  const ParserTestResult({
    required this.outcome,
    this.matchedRuleName,
    this.direction,
    this.parsedAmountIdr,
    this.parsedCurrency,
    this.parsedOriginalMinor,
    this.detectedPocketName,
    required this.triggersLargeConfirm,
    required this.summaryMessage,
  });

  final ParserTestOutcome outcome;
  final String? matchedRuleName;
  final RuleDirection? direction;
  final int? parsedAmountIdr;
  final String? parsedCurrency;
  final int? parsedOriginalMinor;
  final String? detectedPocketName;
  final bool triggersLargeConfirm;
  final String summaryMessage;
}
