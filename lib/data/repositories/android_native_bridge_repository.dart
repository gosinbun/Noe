import 'package:noe/core/state/api_result.dart';
import 'package:noe/data/bridge/native_bridge_datasource.dart';
import 'package:noe/domain/entities/native_bridge_models.dart';
import 'package:noe/domain/repositories/analytics_export_repository.dart';

/// Production `NativeBridgeRepository` backed by Kotlin `MethodChannel` + `EventChannel`.
final class AndroidNativeBridgeRepository implements NativeBridgeRepository {
  const AndroidNativeBridgeRepository(this._datasource);

  final NativeBridgeDatasource _datasource;

  @override
  Future<ApiResult<List<StagingNotificationModel>>> getPendingStaging({
    int limit = 100,
  }) async {
    final res = await _datasource.invokeEnvelope(
      'getPendingStaging',
      <String, Object?>{'limit': limit},
    );
    if (!res.success) {
      return ApiResult.fail(message: res.message, code: res.primaryErrorCode);
    }
    return ApiResult.ok(_extractItems(res.data), message: res.message);
  }

  @override
  Future<ApiResult<int>> ackDrained(List<int> ids, {int purgeDays = 7}) async {
    final res = await _datasource.invokeEnvelope(
      'ackDrained',
      <String, Object?>{'ids': ids, 'purgeDays': purgeDays},
    );
    if (!res.success) {
      return ApiResult.fail(message: res.message, code: res.primaryErrorCode);
    }
    final count = (res.data?['updatedCount'] as num?)?.toInt() ?? ids.length;
    return ApiResult.ok(count, message: res.message);
  }

  @override
  Future<ApiResult<List<StagingNotificationModel>>> getFailedStaging({
    int limit = 100,
  }) async {
    final res = await _datasource.invokeEnvelope(
      'getFailedStaging',
      <String, Object?>{'limit': limit},
    );
    if (!res.success) {
      return ApiResult.ok(const <StagingNotificationModel>[]);
    }
    return ApiResult.ok(_extractItems(res.data), message: res.message);
  }

  @override
  Future<ApiResult<bool>> resolveFailedStaging(
    int stagingId, {
    int purgeDays = 7,
  }) async {
    final res = await _datasource.invokeEnvelope(
      'resolveFailedStaging',
      <String, Object?>{'stagingId': stagingId, 'purgeDays': purgeDays},
    );
    if (!res.success) {
      return ApiResult.fail(message: res.message, code: res.primaryErrorCode);
    }
    return ApiResult.ok(res.data?['updated'] == true, message: res.message);
  }

  @override
  Future<ApiResult<bool>> dismissFailedStaging(
    int stagingId, {
    int purgeDays = 7,
  }) async {
    final res = await _datasource.invokeEnvelope(
      'dismissFailedStaging',
      <String, Object?>{'stagingId': stagingId, 'purgeDays': purgeDays},
    );
    if (!res.success) {
      return ApiResult.fail(message: res.message, code: res.primaryErrorCode);
    }
    return ApiResult.ok(res.data?['updated'] == true, message: res.message);
  }

  @override
  Future<ApiResult<ListenerHealthModel>> getListenerHealth() async {
    final res = await _datasource.invokeEnvelope('getListenerHealth');
    if (!res.success) {
      return ApiResult.ok(
        const ListenerHealthModel(
          permissionGranted: false,
          serviceConnected: false,
          batteryUnrestricted: false,
        ),
      );
    }
    final d = res.data ?? const <String, Object?>{};
    final lastMs = (d['lastEventAt'] as num?)?.toInt();
    return ApiResult.ok(
      ListenerHealthModel(
        permissionGranted: d['permissionGranted'] == true,
        serviceConnected: d['serviceConnected'] == true,
        batteryUnrestricted: d['batteryUnrestricted'] == true,
        lastEventAt: lastMs != null
            ? DateTime.fromMillisecondsSinceEpoch(lastMs)
            : null,
      ),
    );
  }

  @override
  Future<ApiResult<bool>> openSystemSettings(String target) async {
    final res = await _datasource.invokeEnvelope(
      'openSystemSettings',
      <String, Object?>{'target': target},
    );
    if (!res.success) {
      return ApiResult.fail(message: res.message, code: res.primaryErrorCode);
    }
    return ApiResult.ok(res.data?['opened'] == true, message: res.message);
  }

  @override
  Future<ApiResult<LaunchIntentModel>> consumeLaunchIntent() async {
    final res = await _datasource.invokeEnvelope('consumeLaunchIntent');
    if (!res.success) {
      return ApiResult.ok(const LaunchIntentModel());
    }
    final d = res.data ?? const <String, Object?>{};
    return ApiResult.ok(
      LaunchIntentModel(
        action: d['action'] as String?,
        stagingId: (d['stagingId'] as num?)?.toInt(),
        notificationHash: d['notificationHash'] as String?,
      ),
    );
  }

  @override
  Stream<StagingStreamEvent> watchStagingEvents() => _datasource.watchEvents();

  List<StagingNotificationModel> _extractItems(Map<String, Object?>? data) {
    final raw = data?['items'];
    if (raw is! List<Object?>) return const <StagingNotificationModel>[];
    final out = <StagingNotificationModel>[];
    for (final item in raw) {
      final parsed = NativeBridgeDatasource.parseStagingItem(item);
      if (parsed != null) out.add(parsed);
    }
    return out;
  }
}
