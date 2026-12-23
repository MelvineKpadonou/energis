import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'auth_service.dart';

class AdminService {
  static Map<String, String> get _h => AuthService.instance.headers;

  static Uri _url(String chemin) =>
      Uri.parse('${ApiConfig.baseUrl}/admin/$chemin');

  static const _delai = Duration(seconds: 15);

  static Future<Map<String, dynamic>> statistiquesZone() async {
    final r = await http
        .get(_url('statistiques-zone'), headers: _h)
        .timeout(_delai);
    _verifier(r);
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  static Future<List<Map<String, dynamic>>> historiqueValidation() async {
    final r = await http
        .get(_url('historique-validation'), headers: _h)
        .timeout(_delai);
    _verifier(r);
    final decoded = jsonDecode(r.body) as List<dynamic>;
    return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<Map<String, dynamic>> historiqueSuppression() async {
    final r = await http
        .get(_url('historique-suppression'), headers: _h)
        .timeout(_delai);
    _verifier(r);
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  static Future<List<Map<String, dynamic>>> historiqueBlocage() async {
    final r = await http
        .get(_url('historique-blocage'), headers: _h)
        .timeout(_delai);
    _verifier(r);
    final decoded = jsonDecode(r.body) as List<dynamic>;
    return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<Map<String, dynamic>> validerGerant(int userId) async {
    final r = await http
        .post(_url('gerants/$userId/valider'), headers: _h)
        .timeout(_delai);
    _verifier(r, ok: [200]);
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> envoyerAnnonce(
    String titre,
    String message, {
    String? zone,
    String cible = 'tous',
  }) async {
    final r = await http
        .post(
          _url('annonce'),
          headers: _h,
          body: jsonEncode({
            'titre': titre,
            'message': message,
            'zone': zone,
            'cible': cible,
          }),
        )
        .timeout(_delai);
    _verifier(r, ok: [200, 201]);
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  static void _verifier(http.Response r, {List<int> ok = const [200, 201]}) {
    if (r.statusCode == 401) {
      AuthService.instance.logout();
      throw Exception('Session expirée');
    }
    if (!ok.contains(r.statusCode)) {
      throw Exception('Erreur serveur (${r.statusCode})');
    }
  }

  static Future<Map<String, dynamic>> bloquerGerant(int userId) async {
    final r = await http
        .post(_url('gerants/$userId/bloquer'), headers: _h)
        .timeout(_delai);
    _verifier(r, ok: [200]);
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> debloquerGerant(int userId) async {
    final r = await http
        .post(_url('gerants/$userId/debloquer'), headers: _h)
        .timeout(_delai);
    _verifier(r, ok: [200]);
    return jsonDecode(r.body) as Map<String, dynamic>;
  }
}
