import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/app_user.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _storage = const FlutterSecureStorage();
  final ValueNotifier<AppUser?> user = ValueNotifier(null);
  String? _token;

  Map<String, String> get headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<void> restoreSession() async {
    _token = await _storage.read(key: 'token');
    if (_token == null) return;
    try {
      final r = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/me'), headers: headers)
          .timeout(const Duration(seconds: 10));
      if (r.statusCode == 200) {
        user.value = AppUser.fromJson(jsonDecode(r.body));
        debugPrint('Session restaurée: ${user.value?.nomComplet}');
      } else if (r.statusCode == 401) {
        await _clear();
        debugPrint('Session expirée lors du restore');
      } else {
        debugPrint('Statut inconnu lors du restore: ${r.statusCode}');
      }
    } catch (e) {
      debugPrint('Erreur restoreSession: $e');
      // On conserve l'ancien user ou on le clear selon les besoins
      // Ici on préfère clear pour forcer une nouvelle tentative de login
      await _clear();
    }
  }

  Future<String?> login(String email, String password) => _auth('login', {'email': email, 'password': password});

  Future<String?> register({
    required String nom,
    required String prenom,
    required String email,
    required String password,
    required String role,
  }) => _auth('register', {
    'nom': nom,
    'prenom': prenom,
    'email': email,
    'password': password,
    'role': role,
  });

  Future<String?> _auth(String path, Map<String, String> body) async {
    try {
      final r = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/$path'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
      final data = jsonDecode(r.body);

      if (r.statusCode == 200 || r.statusCode == 201) {
        _token = data['token'];
        await _storage.write(key: 'token', value: _token);
        user.value = AppUser.fromJson(data['user']);
        return null;
      }
      if (r.statusCode == 422) {
        final errors = data['errors'] as Map<String, dynamic>;
        return errors.values.first[0].toString();
      }
      return data['message']?.toString() ?? 'Une erreur est survenue';
    } catch (e) {
      return 'Impossible de joindre le serveur';
    }
  }

  Future<void> logout() async {
    try {
      await http.post(
        Uri.parse('${ApiConfig.baseUrl}/logout'),
        headers: headers,
      );
      debugPrint('Logout Laravel réussi');
    } catch (e) {
      debugPrint('Erreur logout Laravel: $e');
    }
    await _clear();
    debugPrint('Session claire, user.value = ${user.value}');
  }

  Future<String?> updateProfil({
    required String nom,
    required String prenom,
    required String email,
  }) async {
    try {
      final r = await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}/profil'),
            headers: headers,
            body: jsonEncode({'nom': nom, 'prenom': prenom, 'email': email}),
          )
          .timeout(const Duration(seconds: 15));
      if (r.statusCode == 200) {
        user.value = AppUser.fromJson(jsonDecode(r.body));
        return null;
      }
      return _erreur(r);
    } catch (e) {
      return 'Impossible de joindre le serveur';
    }
  }

  Future<String?> changerMotDePasse({
    required String actuel,
    required String nouveau,
    required String confirmation,
  }) async {
    try {
      final r = await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}/profil/mot-de-passe'),
            headers: headers,
            body: jsonEncode({
              'mot_de_passe_actuel': actuel,
              'nouveau_mot_de_passe': nouveau,
              'nouveau_mot_de_passe_confirmation': confirmation,
            }),
          )
          .timeout(const Duration(seconds: 15));
      return r.statusCode == 200 ? null : _erreur(r);
    } catch (e) {
      return 'Impossible de joindre le serveur';
    }
  }

  String _erreur(http.Response r) {
    if (r.statusCode == 401) {
      logout();
      return 'Session expirée';
    }
    if (r.statusCode == 422) {
      final errors = jsonDecode(r.body)['errors'] as Map<String, dynamic>;
      return errors.values.first[0].toString();
    }
    return 'Erreur serveur (${r.statusCode})';
  }

  Future<void> _clear() async {
    _token = null;
    await _storage.delete(key: 'token');
    user.value = null;
  }
}