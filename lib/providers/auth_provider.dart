import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:upi_pay_app/data/datasources/local/mock_auth_source.dart';
import 'package:upi_pay_app/data/repositories/auth_repository_impl.dart';
import 'package:upi_pay_app/domain/entities/user_entity.dart';
import 'package:upi_pay_app/domain/repositories/auth_repository.dart';

// ─── Data Sources ──────────────────────────────────────────
final mockAuthSourceProvider = Provider<MockAuthSource>((ref) {
  return MockAuthSource();
});

// ─── Repository ────────────────────────────────────────────
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.read(mockAuthSourceProvider));
});

// ─── Auth State ────────────────────────────────────────────

/// Tracks the current authentication state.
class AuthState {
  final bool isAuthenticated;
  final UserEntity? user;
  final bool isLoading;
  final String? error;

  const AuthState({
    this.isAuthenticated = false,
    this.user,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    UserEntity? user,
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthState());

  Future<void> sendOtp(String phone) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.sendOtp(phone);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (_) => state = state.copyWith(isLoading: false),
    );
  }

  Future<bool> verifyOtp(String phone, String otp) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.verifyOtp(phone, otp);
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (user) {
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          user: user,
        );
        return true;
      },
    );
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState();
  }

  Future<void> checkAuthState() async {
    final isLoggedIn = await _repository.isLoggedIn();
    if (isLoggedIn) {
      final user = await _repository.getCurrentUser();
      state = AuthState(isAuthenticated: true, user: user);
    }
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});

/// Convenience provider for current user
final currentUserProvider = Provider<UserEntity?>((ref) {
  return ref.watch(authProvider).user;
});
