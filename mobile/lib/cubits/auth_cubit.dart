import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../data/local_db.dart';
import '../models/app_user.dart';
import '../services/api_service.dart';

class AuthState {
  const AuthState({this.loading = false, this.user, this.error});
  final bool loading;
  final AppUser? user;
  final String? error;
  AuthState copyWith({
    bool? loading,
    AppUser? user,
    String? error,
    bool clearError = false,
  }) => AuthState(
    loading: loading ?? this.loading,
    user: user ?? this.user,
    error: clearError ? null : (error ?? this.error),
  );
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this.api, this.db) : super(const AuthState());
  final ApiService api;
  final LocalDb? db;
  Future<void> bootstrap() async {
    if (ApiConfig.offlineFirst && db != null) {
      final session = await db!.readSession();
      if (session == null) return;
      api.token = session['token'] as String;
      final local = AppUser.fromMap(
        Map<String, dynamic>.from(
          jsonDecode(session['user_json'] as String) as Map,
        ),
      );
      emit(AuthState(user: local));
      try {
        final user = await api.me();
        await db!.saveSession(api.token!, user);
        emit(AuthState(user: user));
      } on ApiException catch (e) {
        if (e.statusCode == 401) {
          await db!.clearSession();
          api.token = null;
          emit(const AuthState());
        }
      } catch (_) {}
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final raw = prefs.getString('user');
    if (token == null || raw == null) return;
    api.token = token;
    final local = AppUser.fromMap(
      Map<String, dynamic>.from(jsonDecode(raw) as Map),
    );
    emit(AuthState(user: local));
    try {
      final user = await api.me();
      await _store(token, user);
    } catch (_) {}
  }

  Future<void> _store(String token, AppUser user) async {
    api.token = token;
    if (ApiConfig.offlineFirst && db != null) {
      await db!.saveSession(token, user);
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      await prefs.setString('user', jsonEncode(user.toMap()));
    }
    emit(AuthState(user: user));
  }

  Future<void> login(String email, String password) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final result = await api.login(email, password);
      await _store(result.token, result.user);
    } catch (e) {
      emit(AuthState(user: state.user, error: e.toString()));
    }
  }

  Future<void> register(String name, String email, String password) async {
    emit(state.copyWith(loading: true, clearError: true));
    try {
      final result = await api.register(name, email, password);
      await _store(result.token, result.user);
    } catch (e) {
      emit(AuthState(user: state.user, error: e.toString()));
    }
  }

  Future<void> logout() async {
    try {
      await api.logout();
    } catch (_) {}
    if (ApiConfig.offlineFirst && db != null) {
      await db!.clearSession();
    } else {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      await prefs.remove('user');
    }
    api.token = null;
    emit(const AuthState());
  }
}
