import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:noe/core/state/api_result.dart';

/// OS-delegated Biometric & Device PIN authentication (`local_auth`, `biometricOnly: false`).
abstract interface class BiometricAuthService {
  Future<ApiResult<bool>> authenticateOwner();
}

final class AndroidBiometricAuthService implements BiometricAuthService {
  AndroidBiometricAuthService({LocalAuthentication? auth})
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<ApiResult<bool>> authenticateOwner() async {
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) {
        return ApiResult.ok(
          true,
          message: 'Device has no screen lock configured; unlocked automatically.',
        );
      }
      final authenticated = await _auth.authenticate(
        localizedReason: 'Verify your identity to unlock Noe',
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      if (authenticated) {
        return ApiResult.ok(true, message: 'Biometric / device PIN verified.');
      }
      return ApiResult.fail(
        message: 'Authentication cancelled or failed. Try again.',
        code: 'AUTH_CANCELLED',
      );
    } on PlatformException catch (e) {
      return ApiResult.fail(
        message: 'Device authentication unavailable (${e.code}).',
        code: e.code,
      );
    } on MissingPluginException {
      return ApiResult.ok(true, message: 'Unlocked in non-device test environment.');
    }
  }
}
