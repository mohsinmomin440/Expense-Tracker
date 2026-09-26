import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/biometric_service.dart';
import 'settings_provider.dart';

class AuthLockNotifier extends StateNotifier<bool> {
  final Ref _ref;
  final BiometricService _biometricService = BiometricService();

  AuthLockNotifier(this._ref) : super(false) {
    _init();
  }

  void _init() {
    final settings = _ref.read(settingsProvider);
    if (settings.appLockEnabled) {
      state = true; // Initially locked if app lock is enabled
    }
  }

  void lock() {
    final settings = _ref.read(settingsProvider);
    if (settings.appLockEnabled) {
      state = true;
    }
  }

  bool unlockWithPin(String enteredPin) {
    final settings = _ref.read(settingsProvider);
    if (settings.pinCode == enteredPin) {
      state = false;
      return true;
    }
    return false;
  }

  Future<bool> unlockWithBiometrics() async {
    final settings = _ref.read(settingsProvider);
    if (!settings.biometricEnabled) return false;

    final success = await _biometricService.authenticate(
      reason: 'Unlock ExpenseFlow with Biometrics',
    );
    if (success) {
      state = false;
      return true;
    }
    return false;
  }
}

final authLockProvider = StateNotifierProvider<AuthLockNotifier, bool>((ref) {
  return AuthLockNotifier(ref);
});
