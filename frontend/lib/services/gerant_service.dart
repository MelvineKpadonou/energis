import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/gerant.dart';
import 'auth_service.dart';

/// Tous les appels à Laravel pour le gérant
class GerantService {
  static Map<String, String> get _h => AuthService.instance.headers;

  static Uri _url(String chemin) =>
      Uri.parse('${ApiConfig.baseUrl}/gerant/$chemin');

  static const _delai = Duration(seconds: 15);

  static Future<List<StationGerant>> stations() async {
    final r = await http.get(_url('stations'), headers: _h).timeout(_delai);
    _verifier(r);
    return (jsonDecode(r.body) as List)
        .map((e) => StationGerant.fromJson(e))
        .toList();
  }

  static Future<void> creerStation({
  required String nom,
  required String adresse,
  String? horaires,
  double? latitude,
  double? longitude,
}) async {
  final body = <String, dynamic>{
    'nom': nom,
    'adresse': adresse,
    if (horaires != null) 'horaires': horaires,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
  };

  final r = await http.post(
    _url('stations'),
    headers: _h,
    body: jsonEncode(body),
  ).timeout(_delai);
  _verifier(r, ok: [201]);
}

  static Future<void> modifierHoraires(int stationId, String horaires) async {
    final r = await http
        .patch(
          _url('stations/$stationId'),
          headers: _h,
          body: jsonEncode({'horaires': horaires}),
        )
        .timeout(_delai);
    _verifier(r);
  }

  static Future<void> modifierStatut(int id, String statut) async {
    final r = await http
        .patch(
          _url('disponibilites/$id'),
          headers: _h,
          body: jsonEncode({'statut': statut}),
        )
        .timeout(_delai);
    _verifier(r);
  }

  static Future<void> modifierPrix(int id, double prix) async {
    final r = await http
        .patch(
          _url('disponibilites/$id'),
          headers: _h,
          body: jsonEncode({'prix': prix}),
        )
        .timeout(_delai);
    _verifier(r);
  }

  static Future<void> modifierStock(
    int id,
    double quantite,
    double seuil,
  ) async {
    final r = await http
        .put(
          _url('disponibilites/$id/stock'),
          headers: _h,
          body: jsonEncode({'quantite': quantite, 'seuil_alerte': seuil}),
        )
        .timeout(_delai);
    _verifier(r);
  }

  static Future<void> approvisionner(int id, double quantite) async {
    final r = await http
        .post(
          _url('disponibilites/$id/approvisionnements'),
          headers: _h,
          body: jsonEncode({'quantite': quantite}),
        )
        .timeout(_delai);
    _verifier(r, ok: [200, 201]);
  }

  static Future<Historique> historique(int stationId) async {
    final r = await http
        .get(_url('stations/$stationId/historique'), headers: _h)
        .timeout(_delai);
    _verifier(r);
    final j = jsonDecode(r.body);
    return Historique(
      (j['changements'] as List)
          .map((e) => ChangementStatut.fromJson(e))
          .toList(),
      (j['approvisionnements'] as List)
          .map((e) => Livraison.fromJson(e))
          .toList(),
    );
  }

  static void _verifier(http.Response r, {List<int> ok = const [200]}) {
    if (r.statusCode == 401) {
      AuthService.instance.logout();
      throw Exception('Session expirée');
    }
    if (!ok.contains(r.statusCode)) {
      throw Exception('Erreur serveur (${r.statusCode})');
    }
  }
}
