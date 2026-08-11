import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final String? phone;
  final String? firstName;

  const AuthState({this.status = AuthStatus.unknown, this.phone, this.firstName});

  AuthState copyWith({AuthStatus? status, String? phone, String? firstName}) => AuthState(
        status: status ?? this.status,
        phone: phone ?? this.phone,
        firstName: firstName ?? this.firstName,
      );
}

/// Autentifikatsiya holatini boshqaruvchi global notifier.
/// Ilova ishga tushganda saqlangan sessiyani tekshiradi.
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repo;
  AuthNotifier(this._repo) : super(const AuthState()) {
    _checkSession();
  }

  Future<void> _checkSession() async {
    final hasSession = await _repo.hasSession();
    state = state.copyWith(status: hasSession ? AuthStatus.authenticated : AuthStatus.unauthenticated);
  }

  Future<int> sendOtp(String phone, String purpose) => _repo.sendOtp(phone: phone, purpose: purpose);

  Future<void> verifyOtp({
    required String phone,
    required String code,
    required String purpose,
    String? firstName,
  }) async {
    final user = await _repo.verifyOtp(phone: phone, code: code, purpose: purpose, firstName: firstName);
    state = state.copyWith(
      status: AuthStatus.authenticated,
      phone: user['phone'] as String?,
      firstName: user['firstName'] as String?,
    );
  }

  Future<void> logout() async {
    await _repo.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref.watch(authRepositoryProvider)),
);
