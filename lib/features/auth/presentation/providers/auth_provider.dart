import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/company_context_model.dart';
import '../../domain/repositories/auth_repository.dart';

/// Provider for [AuthRepository] instance.
final authRepositoryProvider = Provider((ref) => AuthRepository());

/// Theme mode provider (`false` = light, `true` = dark).
final themeModeProvider = StateProvider<bool>((ref) => false);

/// Authenticated Company, Financial Years, Branches, and Permissions context provider.
final companyContextProvider = FutureProvider<CompanyContextModel>((ref) async {
  final repo = ref.watch(authRepositoryProvider);
  final res = await repo.getCompanyContext();
  return res.data ?? CompanyContextModel.defaultFallback();
});

class AuthState {
  final bool obscurePassword;
  final bool rememberMe;
  final bool isLoading;
  final String? errorMessage;
  final String? statusMessage;

  AuthState({
    this.obscurePassword = true,
    this.rememberMe = false,
    this.isLoading = false,
    this.errorMessage,
    this.statusMessage,
  });

  AuthState copyWith({
    bool? obscurePassword,
    bool? rememberMe,
    bool? isLoading,
    String? errorMessage,
    String? statusMessage,
  }) {
    return AuthState(
      obscurePassword: obscurePassword ?? this.obscurePassword,
      rememberMe: rememberMe ?? this.rememberMe,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      statusMessage: statusMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(AuthState());

  void toggleObscurePassword() {
    state = state.copyWith(obscurePassword: !state.obscurePassword);
  }

  void toggleRememberMe(bool? value) {
    state = state.copyWith(rememberMe: value ?? !state.rememberMe);
  }

  /// Performs login via [AuthRepository] and records the exact API `message` for UI display.
  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null, statusMessage: null);
    try {
      final response = await _repository.login(email, password);
      final ok = response.status == 'success';
      state = state.copyWith(
        isLoading: false,
        statusMessage: ok ? response.message : null,
        errorMessage: ok ? null : (response.message ?? 'Login failed'),
      );
      return ok;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  /// Performs logout, clearing backend session, local storage, and in-memory tokens.
  Future<void> logout() async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await _repository.logout();
    } finally {
      state = AuthState();
    }
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});
