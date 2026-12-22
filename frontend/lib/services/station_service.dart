import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/station.dart';
import 'auth_service.dart';

class StationService {
  static Future<List<Produit>> produits() async {
    final r = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/produits'),
            headers: AuthService.instance.headers)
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

    final r = await http
        .get(uri, headers: AuthService.instance.headers)
        .timeout(const Duration(seconds: 15));
    _verifier(r);
    return (jsonDecode(r.body) as List).map((e) => Station.fromJson(e)).toList();
  }

  static void _verifier(http.Response r) {
    if (r.statusCode == 401) {
      AuthService.instance.logout(); // jeton expiré : retour à la connexion
      throw Exception('Session expirée');
    }
    if (r.statusCode != 200) {
      throw Exception('Erreur serveur (${r.statusCode})');
    }
  }
}