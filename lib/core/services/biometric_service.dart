import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  static final BiometricService _instance = BiometricService._internal();
  factory BiometricService() => _instance;
  BiometricService._internal();

  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> isBiometricsAvailable() async {
    try {
      final bool canCheck = await _auth.canCheckBiometrics;
      final bool isDeviceSupported = await _auth.isDeviceSupported();
      return canCheck || isDeviceSupported;
    } on PlatformException catch (e) {
      log('Biometrics availability check failed: $e');
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } on PlatformException catch (e) {
      log('Get available biometrics failed: $e');
      return [];
    }
  }

  Future<bool> authenticate({String reason = 'Authenticate to access ExpenseFlow'}) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
      );
    } on PlatformException catch (e) {
      log('Authentication error: $e');
      return false;
    } catch (e) {
      log('Authentication unexpected error: $e');
      return false;
    }
  }
}
