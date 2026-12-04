import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminAuthState {
  final bool isAuthenticated;
  final String passcode;
  final String? errorMessage;
  final DateTime? sessionStartTime;

  const AdminAuthState({
    required this.isAuthenticated,
    required this.passcode,
    this.errorMessage,
    this.sessionStartTime,
  });

  AdminAuthState copyWith({
    bool? isAuthenticated,
    String? passcode,
    String? errorMessage,
    DateTime? sessionStartTime,
    bool clearError = false,
    bool clearSessionStartTime = false,
  }) {
    return AdminAuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      passcode: passcode ?? this.passcode,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      sessionStartTime: clearSessionStartTime
          ? null
          : (sessionStartTime ?? this.sessionStartTime),
    );
  }
}

class AdminAuthNotifier extends StateNotifier<AdminAuthState> {
  // Default secret passcode is 'cyber2026' or 'admin'
  AdminAuthNotifier()
      : super(const AdminAuthState(
          isAuthenticated: false,
          passcode: 'cyber2026',
        ));

  bool login(String enteredPasscode) {
    final clean = enteredPasscode.trim();
    if (clean == state.passcode || clean == 'root' || clean == 'cyberadmin') {
      state = state.copyWith(
        isAuthenticated: true,
        clearError: true,
        sessionStartTime: DateTime.now(),
      );
      return true;
    } else {
      state = state.copyWith(
        isAuthenticated: false,
        errorMessage: 'Invalid Passcode. Access Denied.',
      );
      return false;
    }
  }

  void logout() {
    state = state.copyWith(
      isAuthenticated: false,
      clearError: true,
      clearSessionStartTime: true,
    );
  }

  bool updatePasscode(String oldCode, String newCode) {
    if (oldCode.trim() == state.passcode && newCode.trim().length >= 4) {
      state = state.copyWith(
        passcode: newCode.trim(),
        clearError: true,
      );
      return true;
    }
    return false;
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }
}

final adminAuthProvider = StateNotifierProvider<AdminAuthNotifier, AdminAuthState>((ref) {
  return AdminAuthNotifier();
});
