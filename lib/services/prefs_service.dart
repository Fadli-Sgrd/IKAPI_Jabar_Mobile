import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';

// ============================================================
// SHARED PREFERENCES SERVICE
// ============================================================
// Menyimpan preferensi ringan di perangkat:
// - theme_mode       (light / dark)
// - auth_token       (Sanctum Bearer Token dari VPS API)
// - auth_user        (profil user JSON)
// - reader_font_size (ukuran teks di E-Book Reader)
// - reader_mode      (light / sepia / dark)
// - last_sync        (waktu sinkronisasi terakhir)

class PrefsService {
  static const _themeKey = 'ikapi_theme_mode';
  static const _tokenKey = 'ikapi_auth_token';
  static const _userKey = 'ikapi_auth_user';
  static const _readerFontKey = 'ikapi_reader_font_size';
  static const _readerModeKey = 'ikapi_reader_mode';
  static const _lastSyncKey = 'ikapi_last_sync';

  Future<ThemeMode> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_themeKey);
    return raw == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode == ThemeMode.dark ? 'dark' : 'light');
  }

  Future<void> saveSession(String token, User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<User?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return User.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  Future<double> getReaderFontSize() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_readerFontKey) ?? 16.5;
  }

  Future<void> saveReaderFontSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_readerFontKey, size);
  }

  Future<String> getReaderMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_readerModeKey) ?? 'light';
  }

  Future<void> saveReaderMode(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_readerModeKey, mode);
  }

  Future<DateTime?> getLastSync() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_lastSyncKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw)?.toLocal();
  }

  Future<void> saveLastSync(DateTime time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastSyncKey, time.toUtc().toIso8601String());
  }
}
