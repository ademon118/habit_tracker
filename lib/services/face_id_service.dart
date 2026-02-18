import 'dart:io';
import 'package:local_auth/local_auth.dart';

/// Face ID (iOS) authentication for protecting the settings page.
class FaceIdService {
  static final LocalAuthentication _auth = LocalAuthentication();

  /// Returns true if Face ID (or Touch ID on older iOS) is available and enrolled.
  static Future<bool> get isAvailable async {
    if (!Platform.isIOS) return false;
    try {
      final canCheck = await _auth.canCheckBiometrics;
      if (!canCheck) return false;
      final biometrics = await _auth.getAvailableBiometrics();
      // On iOS: face = Face ID, fingerprint = Touch ID. Require at least one.
      return biometrics.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Returns true if Face ID (not Touch ID) is available. Use this to require Face ID only.
  static Future<bool> get isFaceIdAvailable async {
    if (!Platform.isIOS) return false;
    try {
      final canCheck = await _auth.canCheckBiometrics;
      if (!canCheck) return false;
      final biometrics = await _auth.getAvailableBiometrics();
      return biometrics.contains(BiometricType.face);
    } catch (_) {
      return false;
    }
  }

  /// Authenticates with:
  /// - **iOS**: Face ID (or Touch ID fallback) – biometric only, no passcode.
  /// - **macOS**: system authentication dialog (Touch ID or macOS account password).
  /// - **Other platforms**: returns true so Settings can open without extra auth.
  /// Returns true if authentication succeeded (or not required), false otherwise.
  static Future<bool> authenticate({String reason = 'Authenticate to open Settings'}) async {
    // iOS: require biometrics (Face ID preferred, Touch ID fallback).
    if (Platform.isIOS) {
      try {
        final available = await isFaceIdAvailable;
        if (!available) {
          // Fallback: if only Touch ID is available, still allow biometric auth.
          final anyBiometric = await isAvailable;
          if (!anyBiometric) return false;
        }
        return await _auth.authenticate(
          localizedReason: reason,
          options: const AuthenticationOptions(
            biometricOnly: true,
            stickyAuth: true,
          ),
        );
      } catch (_) {
        return false;
      }
    }

    // macOS: show system authentication sheet (Touch ID or macOS password).
    if (Platform.isMacOS) {
      try {
        return await _auth.authenticate(
          localizedReason: reason,
          // Default options: allow device (password) auth in addition to biometrics.
          options: const AuthenticationOptions(
            biometricOnly: false,
            stickyAuth: true,
          ),
        );
      } catch (_) {
        return false;
      }
    }

    // Other platforms: don't block opening Settings.
    return true;
  }
}
