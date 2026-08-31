import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../data/datasources/hive_service.dart';

class SecurityState {
  final bool isBiometricEnabled;
  final bool isLocked;
  final bool canCheckBiometrics;
  final String errorMessage;

  const SecurityState({
    required this.isBiometricEnabled,
    required this.isLocked,
    required this.canCheckBiometrics,
    this.errorMessage = '',
  });

  SecurityState copyWith({
    bool? isBiometricEnabled,
    bool? isLocked,
    bool? canCheckBiometrics,
    String? errorMessage,
  }) {
    return SecurityState(
      isBiometricEnabled: isBiometricEnabled ?? this.isBiometricEnabled,
      isLocked: isLocked ?? this.isLocked,
      canCheckBiometrics: canCheckBiometrics ?? this.canCheckBiometrics,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class SecurityController extends StateNotifier<SecurityState> {
  final LocalAuthentication _auth = LocalAuthentication();
  static const String _biometricKey = 'biometric_enabled';

  SecurityController()
      : super(const SecurityState(
          isBiometricEnabled: false,
          isLocked: false,
          canCheckBiometrics: false,
        )) {
    _initSecurity();
  }

  Future<void> _initSecurity() async {
    final box = Hive.box(HiveService.settingsBoxName);
    final enabled = box.get(_biometricKey, defaultValue: false) as bool;

    bool canCheck = false;
    try {
      final isDeviceSupported = await _auth.isDeviceSupported();
      final canCheckBio = await _auth.canCheckBiometrics;
      canCheck = isDeviceSupported && canCheckBio;
    } catch (_) {
      canCheck = false;
    }

    state = state.copyWith(
      isBiometricEnabled: enabled,
      canCheckBiometrics: canCheck,
      isLocked: enabled, // Lock app on startup if biometrics is enabled
    );
  }

  Future<bool> toggleBiometrics(bool enable) async {
    if (enable) {
      final authenticated = await authenticate();
      if (!authenticated) return false;
    }

    final box = Hive.box(HiveService.settingsBoxName);
    await box.put(_biometricKey, enable);

    state = state.copyWith(
      isBiometricEnabled: enable,
      isLocked: false,
    );
    return true;
  }

  Future<bool> authenticate() async {
    try {
      final authenticated = await _auth.authenticate(
        localizedReason: 'Authenticate to access Flowfi financial data',
      );

      if (authenticated) {
        state = state.copyWith(isLocked: false, errorMessage: '');
      }
      return authenticated;
    } on PlatformException catch (e) {
      state = state.copyWith(errorMessage: e.message ?? 'Authentication failed');
      return false;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Authentication error');
      return false;
    }
  }

  void lockApp() {
    if (state.isBiometricEnabled) {
      state = state.copyWith(isLocked: true);
    }
  }
}

final securityControllerProvider =
    StateNotifierProvider<SecurityController, SecurityState>((ref) {
  return SecurityController();
});
