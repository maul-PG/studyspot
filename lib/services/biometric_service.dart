import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  static final LocalAuthentication _auth = LocalAuthentication();

  static Future<bool> canCheckBiometrics() async {
    try {
      final canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
      final isDeviceSupported = await _auth.isDeviceSupported();
      return canAuthenticateWithBiometrics || isDeviceSupported;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> authenticate() async {
    try {
      final available = await canCheckBiometrics();
      if (!available) {
        // Fallback simulation for emulators/unsupported environments
        await Future.delayed(const Duration(milliseconds: 900));
        return true;
      }
      return await _auth.authenticate(
        localizedReason: 'Sentuh sensor sidik jari perangkat Anda untuk masuk ke StudySpot',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: false,
        ),
      );
    } on PlatformException catch (_) {
      return false;
    } catch (_) {
      return false;
    }
  }
}
