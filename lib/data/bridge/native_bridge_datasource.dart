import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:noe/core/state/api_result.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/entities/noe_enums.dart';

/// Typed MethodChannel (`com.noe.app/native_bridge`) & EventChannel
/// (`com.noe.app/staging_events`) datasource (`ARCHITECTURE.md §5`).
base class NativeBridgeDatasource {
  const NativeBridgeDatasource({
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  }) : _method = methodChannel ?? const MethodChannel('com.noe.app/native_bridge'),
       _events = eventChannel ?? const EventChannel('com.noe.app/staging_events');

  final MethodChannel _method;
  final EventChannel _events;

  Future<ApiResult<Map<String, Object?>>> invokeEnvelope(
    String method, [
    Map<String, Object?> args = const <String, Object?>{},
  ]) async {
    try {
      final raw = await _method.invokeMethod<String>(method, args);
      if (raw == null || raw.isEmpty) {
        return ApiResult.fail(
          message: 'Empty response from Android bridge.',
          code: 'BRIDGE_EMPTY_RESPONSE',
        );
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map<Object?, Object?>) {
        return ApiResult.fail(
          message: 'Invalid JSON envelope from Android bridge.',
          code: 'BRIDGE_INVALID_JSON',
        );
      }
      final root = _toStringMap(decoded);
      final ok = root['success'] == true;
      final msg = (root['message'] as String?) ?? 'Operation finished.';
      if (!ok) {
        final errs = root['errors'];
        var code = 'NATIVE_BRIDGE_ERROR';
        var detail = msg;
        if (errs is List<Object?> && errs.isNotEmpty) {
          final first = errs.first;
          if (first is Map<Object?, Object?>) {
            final errMap = _toStringMap(first);
            code = (errMap['code'] as String?) ?? code;
            detail = (errMap['detail'] as String?) ?? detail;
          }
        }
        return ApiResult.fail(message: msg, code: code, detail: detail);
      }
      final data = root['data'];
      final dataMap =
          data is Map<Object?, Object?> ? _toStringMap(data) : <String, Object?>{};
      return ApiResult.ok(dataMap, message: msg);
    } on MissingPluginException {
      return ApiResult.fail(
        message: 'Android native bridge is unavailable in this environment.',
        code: 'BRIDGE_UNAVAILABLE',
      );
    } on PlatformException catch (e) {
      return ApiResult.fail(
        message: e.message ?? 'Android native bridge error.',
        code: e.code,
      );
    } on FormatException {
      return ApiResult.fail(
        message: 'Malformed JSON from Android bridge.',
        code: 'BRIDGE_FORMAT_ERROR',
      );
    }
  }

  Stream<StagingStreamEvent> watchEvents() {
    return _events.receiveBroadcastStream().map((Object? raw) {
      if (raw is! String) {
        return StagingStreamEvent(eventType: 'unknown', timestamp: DateTime.now());
      }
      try {
        final decoded = jsonDecode(raw);
        if (decoded is! Map<Object?, Object?>) {
          return StagingStreamEvent(eventType: 'unknown', timestamp: DateTime.now());
        }
        final map = _toStringMap(decoded);
        return StagingStreamEvent(
          eventType: (map['eventType'] as String?) ?? 'unknown',
          parseStatus: parseStagingStatus(map['parseStatus'] as String?),
          stagingId: (map['stagingId'] as num?)?.toInt(),
          packageName: map['packageName'] as String?,
          serviceConnected: map['serviceConnected'] as bool?,
          timestamp: DateTime.fromMillisecondsSinceEpoch(
            (map['timestamp'] as num?)?.toInt() ??
                DateTime.now().millisecondsSinceEpoch,
          ),
        );
      } catch (_) {
        return StagingStreamEvent(eventType: 'unknown', timestamp: DateTime.now());
      }
    });
  }

  static StagingNotificationModel? parseStagingItem(Object? raw) {
    if (raw is! Map<Object?, Object?>) return null;
    final m = _toStringMap(raw);
    final id = (m['id'] as num?)?.toInt();
    final pkg = m['packageName'] as String?;
    final hash = m['fingerprintHash'] as String?;
    if (id == null || pkg == null || hash == null) return null;
    return StagingNotificationModel(
      id: id,
      sbnKey: (m['sbnKey'] as String?) ?? '',
      packageName: pkg,
      appLabel: (m['appLabel'] as String?) ?? pkg,
      titleMasked: (m['titleMasked'] as String?) ?? '',
      bodyMasked: (m['bodyMasked'] as String?) ?? '',
      postedAt: DateTime.fromMillisecondsSinceEpoch(
        (m['postedAt'] as num?)?.toInt() ?? 0,
      ),
      fingerprintHash: hash,
      parseStatus:
          parseStagingStatus(m['parseStatus'] as String?) ??
          StagingParseStatus.parseFailed,
      parsedType: switch (m['parsedType'] as String?) {
        'expense' => TransactionType.expense,
        'transfer' => TransactionType.transfer,
        'income' => TransactionType.income,
        _ => null,
      },
      parsedAmountIdr: (m['parsedAmountIdr'] as num?)?.toInt(),
      parsedCurrency: (m['parsedCurrency'] as String?) ?? 'IDR',
      parsedOriginalMinor: (m['parsedOriginalMinor'] as num?)?.toInt(),
      parsedMerchant: m['parsedMerchant'] as String?,
      matchedAccountId: m['matchedAccountId'] as String?,
      errorReason: m['errorReason'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (m['createdAt'] as num?)?.toInt() ?? 0,
      ),
      drainedAt: (m['drainedAt'] as num?) != null
          ? DateTime.fromMillisecondsSinceEpoch((m['drainedAt'] as num).toInt())
          : null,
      resolvedAt: (m['resolvedAt'] as num?) != null
          ? DateTime.fromMillisecondsSinceEpoch((m['resolvedAt'] as num).toInt())
          : null,
    );
  }

  static StagingParseStatus? parseStagingStatus(String? raw) => switch (raw) {
    'parsed_ready' => StagingParseStatus.parsedReady,
    'parse_failed' => StagingParseStatus.parseFailed,
    'drained' => StagingParseStatus.drained,
    'resolved_manual' => StagingParseStatus.resolvedManual,
    'dismissed' => StagingParseStatus.dismissed,
    _ => null,
  };

  static Map<String, Object?> _toStringMap(Map<Object?, Object?> raw) =>
      <String, Object?>{
        for (final entry in raw.entries)
          if (entry.key is String) entry.key as String: entry.value,
      };
}
