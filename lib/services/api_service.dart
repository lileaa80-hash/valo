import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class ApiService {
  static String get base {
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return android ? 'http://10.0.2.2:8000/api' : 'http://127.0.0.1:8000/api';
  }

  static String? token;
  static AppUser? user;

  static Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  // ===== Token =====
  static Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    token = p.getString('token');
  }

  static Future<void> _saveToken(String? t) async {
    token = t;
    final p = await SharedPreferences.getInstance();
    if (t == null) {
      await p.remove('token');
    } else {
      await p.setString('token', t);
    }
  }

  // ===== Helper HTTP =====
  static Future<http.Response> _get(String path) async {
    try {
      final r = await http.get(Uri.parse('$base$path'), headers: _headers);
      _check(r);
      return r;
    } on http.ClientException {
      throw Exception('Tidak bisa terhubung ke server');
    }
  }

  static Future<http.Response> _post(String path, Map<String, dynamic> body) async {
    try {
      final r = await http.post(
        Uri.parse('$base$path'),
        headers: _headers,
        body: jsonEncode(body),
      );
      _check(r);
      return r;
    } on http.ClientException {
      throw Exception('Tidak bisa terhubung ke server');
    }
  }

  static void _check(http.Response r) {
    if (r.statusCode >= 200 && r.statusCode < 300) return;
    var msg = 'Terjadi kesalahan (${r.statusCode})';
    try {
      final j = jsonDecode(r.body);
      final errors = j['errors'];
      if (errors is Map && errors.isNotEmpty) {
        msg = (errors.values.first as List).first.toString();
      } else if (j['message'] != null) {
        msg = j['message'].toString();
      }
    } catch (_) {}
    throw Exception(msg);
  }

  // ===== Auth =====
  static Future<void> login(String email, String password) async {
    final r = await _post('/login', {'email': email, 'password': password});
    final j = jsonDecode(r.body);
    await _saveToken(j['token']);
    user = AppUser.fromJson(j['user']);
  }

  static Future<void> register(String name, String email, String password) async {
    final r = await _post('/register', {
      'name': name,
      'email': email,
      'password': password,
    });
    final j = jsonDecode(r.body);
    await _saveToken(j['token']);
    user = AppUser.fromJson(j['user']);
  }

  static Future<void> me() async {
    final r = await _get('/me');
    user = AppUser.fromJson(jsonDecode(r.body));
  }

  static Future<void> logout() async {
    try {
      await _post('/logout', {});
    } catch (_) {}
    await _saveToken(null);
    user = null;
  }

  static Future<void> clearSession() async {
    await _saveToken(null);
    user = null;
  }

  // ===== Data =====
  static Future<List<GameMap>> getMaps() async {
    final r = await _get('/maps');
    return (jsonDecode(r.body) as List).map((e) => GameMap.fromJson(e)).toList();
  }

  static Future<GameMap> getMap(int id) async {
    final r = await _get('/maps/$id');
    return GameMap.fromJson(jsonDecode(r.body));
  }

  static Future<List<Agent>> getAgents() async {
    final r = await _get('/agents');
    return (jsonDecode(r.body) as List).map((e) => Agent.fromJson(e)).toList();
  }
}