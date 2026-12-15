import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../data/demo_catalog.dart';
import '../models/category.dart';
import '../models/ebook.dart';
import '../models/user.dart';
import 'prefs_service.dart';

// ============================================================
// API SERVICE IKAPI JABAR (SIAP CONNECT KE VPS REST API)
// ============================================================
// Endpoint yang disiapkan untuk backend Laravel di VPS:
// - POST /auth/login
// - POST /auth/register
// - GET  /auth/me
// - POST /auth/logout
// - GET  /categories
// - GET  /ebooks

class ApiException implements Exception {
  final String message;
  final int statusCode;

  const ApiException(this.message, [this.statusCode = 0]);

  @override
  String toString() => message;
}

class ApiService {
  final http.Client client;
  final PrefsService prefs;
  final String baseUrl;
  final bool useDemoFallback;

  ApiService({
    http.Client? client,
    PrefsService? prefs,
    this.baseUrl = ApiConfig.baseUrl,
    this.useDemoFallback = ApiConfig.useDemoFallback,
  })  : client = client ?? http.Client(),
        prefs = prefs ?? PrefsService();

  Uri _url(String path) => Uri.parse('$baseUrl$path');

  Future<Map<String, String>> _headers({bool withToken = false}) async {
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (withToken) {
      final token = await prefs.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<dynamic> _send(Future<http.Response> Function() req) async {
    http.Response response;
    try {
      response = await req().timeout(ApiConfig.timeout);
    } catch (_) {
      throw ApiException(
        'Server VPS ($baseUrl) belum merespons.',
        0,
      );
    }

    dynamic data;
    try {
      data = response.body.isEmpty ? null : jsonDecode(response.body);
    } catch (_) {
      data = null;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    String msg = 'Terjadi kesalahan server (${response.statusCode})';
    if (data is Map && data['message'] != null) {
      msg = data['message'].toString();
    }
    throw ApiException(msg, response.statusCode);
  }

  Future<({List<Category> categories, List<Ebook> ebooks, bool isDemo})>
      fetchCatalog() async {
    try {
      final catJson = await _send(
        () async => client.get(_url('/categories'), headers: await _headers()),
      );
      final bookJson = await _send(
        () async => client.get(_url('/ebooks'), headers: await _headers()),
      );

      final catList = (catJson is Map ? catJson['data'] : catJson) as List;
      final bookList = (bookJson is Map ? bookJson['data'] : bookJson) as List;

      return (
        categories: catList
            .map((e) => Category.fromJson(e as Map<String, dynamic>))
            .toList(),
        ebooks: bookList
            .map((e) => Ebook.fromJson(e as Map<String, dynamic>))
            .toList(),
        isDemo: false,
      );
    } on ApiException {
      if (!useDemoFallback) rethrow;
      return (
        categories: DemoCatalog.categories,
        ebooks: DemoCatalog.ebooks,
        isDemo: true,
      );
    }
  }

  Future<User> login(String email, String password) async {
    try {
      final data = await _send(() async => client.post(
            _url('/auth/login'),
            headers: await _headers(),
            body: jsonEncode({'email': email, 'password': password}),
          ));
      final user = User.fromJson(data['user'] as Map<String, dynamic>);
      await prefs.saveSession(data['access_token'].toString(), user);
      return user;
    } on ApiException catch (e) {
      if (e.statusCode != 0 || !useDemoFallback) rethrow;
      // Mode Demo UI saat backend VPS belum online
      final demoUser = User(
        id: 1,
        name: email.split('@').first.toUpperCase(),
        email: email,
      );
      await prefs.saveSession('demo-vps-token', demoUser);
      return demoUser;
    }
  }

  Future<User> register(String name, String email, String password) async {
    try {
      final data = await _send(() async => client.post(
            _url('/auth/register'),
            headers: await _headers(),
            body: jsonEncode({
              'name': name,
              'email': email,
              'password': password,
            }),
          ));
      final user = User.fromJson(data['user'] as Map<String, dynamic>);
      await prefs.saveSession(data['access_token'].toString(), user);
      return user;
    } on ApiException catch (e) {
      if (e.statusCode != 0 || !useDemoFallback) rethrow;
      final demoUser = User(id: 1, name: name, email: email);
      await prefs.saveSession('demo-vps-token', demoUser);
      return demoUser;
    }
  }

  Future<User?> getMe() async {
    final token = await prefs.getToken();
    if (token == null || token.isEmpty) return null;
    try {
      final data = await _send(() async => client.get(
            _url('/auth/me'),
            headers: await _headers(withToken: true),
          ));
      final user = User.fromJson(data as Map<String, dynamic>);
      await prefs.saveSession(token, user);
      return user;
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await prefs.clearSession();
        rethrow;
      }
      return prefs.getUser();
    }
  }

  Future<void> logout() async {
    try {
      await _send(() async => client.post(
            _url('/auth/logout'),
            headers: await _headers(withToken: true),
          ));
    } catch (_) {
      // Tetap hapus sesi lokal
    } finally {
      await prefs.clearSession();
    }
  }
}
