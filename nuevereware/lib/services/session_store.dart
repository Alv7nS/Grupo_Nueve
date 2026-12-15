import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

/// Guarda no telemóvel a sessão (token + utilizador) e o endereço do servidor,
/// para não ser preciso iniciar sessão sempre que a app abre.
class SessionStore {
  SessionStore._();

  static const _kToken = 'nueve_token';
  static const _kUser = 'nueve_utilizador';
  static const _kServer = 'nueve_servidor';

  static Future<void> save(String token, AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kToken, token);
    await prefs.setString(_kUser, jsonEncode(user.toJson()));
  }

  /// Devolve (token, utilizador) guardados, ou null se não houver sessão.
  static Future<(String, AppUser)?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_kToken);
    final user = prefs.getString(_kUser);
    if (token == null || user == null) return null;
    try {
      final json = Map<String, dynamic>.from(jsonDecode(user) as Map);
      return (token, AppUser.fromJson(json));
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kUser);
  }

  static Future<String?> loadServer() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kServer);
  }

  static Future<void> saveServer(String? url) async {
    final prefs = await SharedPreferences.getInstance();
    if (url == null || url.trim().isEmpty) {
      await prefs.remove(_kServer);
    } else {
      await prefs.setString(_kServer, url.trim());
    }
  }
}
