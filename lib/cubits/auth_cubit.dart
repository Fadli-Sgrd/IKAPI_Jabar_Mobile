import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/user.dart';
import '../services/api_service.dart';

class AuthState {
  final User? user;
  final bool isLoading;
  final bool isChecking;
  final String? message;
  final bool isError;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.isChecking = false,
    this.message,
    this.isError = false,
  });

  bool get isLoggedIn => user != null;
}

class AuthCubit extends Cubit<AuthState> {
  final ApiService api;

  AuthCubit(this.api) : super(const AuthState(isChecking: true));

  Future<void> checkSession() async {
    try {
      final user = await api.getMe();
      emit(AuthState(user: user));
    } on ApiException catch (e) {
      emit(AuthState(message: e.message, isError: true));
    }
  }

  Future<bool> login(String email, String password) async {
    emit(const AuthState(isLoading: true));
    try {
      final user = await api.login(email, password);
      emit(AuthState(user: user, message: 'Selamat datang, ${user.name}!'));
      return true;
    } on ApiException catch (e) {
      emit(AuthState(message: e.message, isError: true));
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    emit(const AuthState(isLoading: true));
    try {
      final user = await api.register(name, email, password);
      emit(AuthState(user: user, message: 'Akun ${user.name} berhasil dibuat!'));
      return true;
    } on ApiException catch (e) {
      emit(AuthState(message: e.message, isError: true));
      return false;
    }
  }

  Future<void> logout() async {
    emit(AuthState(user: state.user, isLoading: true));
    await api.logout();
    emit(const AuthState(message: 'Berhasil logout dari akun IKAPI Jabar.'));
  }
}
