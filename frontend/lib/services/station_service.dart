import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/station.dart';
import 'auth_service.dart';

class StationService {
  static Map<String, String> get _h => AuthService.instance.headers;

  static Future<List<Produit>> produits() async {
    final r = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/produits'), headers: _h)
        .timeout(const Duration(seconds: 15));
    _verifier(r);
    return (jsonDecode(r.body) as List).map((e) => Produit.fromJson(e)).toList();
  }

  static Future<List<Station>> stations({
    String? q,
    int? produitId,
    bool disponibleSeulement = false,
  }) async {
    final params = <String, String>{
      if (q != null && q.isNotEmpty) 'q': q,
      if (produitId != null) 'produit': '$produitId',
      if (produitId != null && disponibleSeulement) 'statut': 'disponible',
    };
    final uri = Uri.parse('${ApiConfig.baseUrl}/stations')
        .replace(queryParameters: params.isEmpty ? null : params);

    final r = await http.get(uri, headers: _h).timeout(const Duration(seconds: 15));
    _verifier(r);
    return (jsonDecode(r.body) as List).map((e) => Station.fromJson(e)).toList();
  }

  static Future<Station> station(int id) async {
    final r = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/stations/$id'), headers: _h)
        .timeout(const Duration(seconds: 15));
    _verifier(r);
    return Station.fromJson(jsonDecode(r.body));
  }

  static Future<List<Station>> favoris() async {
    final r = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/favoris'), headers: _h)
        .timeout(const Duration(seconds: 15));
    _verifier(r);
    return (jsonDecode(r.body) as List).map((e) => Station.fromJson(e)).toList();
  }

  static Future<void> ajouterFavori(int id) async {
    final r = await http
        .post(Uri.parse('${ApiConfig.baseUrl}/favoris/$id'), headers: _h)
        .timeout(const Duration(seconds: 15));
    _verifier(r, ok: [200, 201]);
  }

  static Future<void> retirerFavori(int id) async {
    final r = await http
        .delete(Uri.parse('${ApiConfig.baseUrl}/favoris/$id'), headers: _h)
        .timeout(const Duration(seconds: 15));
    _verifier(r);
  }

  static void _verifier(http.Response r, {List<int> ok = const [200]}) {
    if (r.statusCode == 401) {
      AuthService.instance.logout(); // jeton expiré : retour à la connexion
      throw Exception('Session expirée');
    }
    if (!ok.contains(r.statusCode)) {
      throw Exception('Erreur serveur (${r.statusCode})');
    }
  }
}