import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/commande.dart';
import 'auth_service.dart';

class CommandeService {
  static Map<String, String> get _h => AuthService.instance.headers;

  static Future<List<Commande>> liste() async {
    final r = await http
        .get(Uri.parse('${ApiConfig.baseUrl}/commandes'), headers: _h)
        .timeout(const Duration(seconds: 15));
    if (r.statusCode == 401) {
      AuthService.instance.logout();
      throw Exception('Session expirée');
    }
    if (r.statusCode != 200)
      throw Exception('Erreur serveur (${r.statusCode})');
    return (jsonDecode(r.body) as List)
        .map((e) => Commande.fromJson(e))
        .toList();
  }

  /// Retourne null si tout va bien, sinon un message d'erreur.
  static Future<String?> commander({
    required int stationId,
    required String typeBouteille,
    required int quantite,
  }) async {
    try {
      final r = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/commandes'),
            headers: _h,
            body: jsonEncode({
              'station_id': stationId,
              'type_bouteille': typeBouteille,
              'quantite': quantite,
            }),
          )
          .timeout(const Duration(seconds: 15));
      return r.statusCode == 201 ? null : _erreur(r);
    } catch (_) {
      return 'Impossible de joindre le serveur';
    }
  }

  static Future<String?> annuler(int id) async {
    try {
      final r = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/commandes/$id/annuler'),
            headers: _h,
          )
          .timeout(const Duration(seconds: 15));
      return r.statusCode == 200 ? null : _erreur(r);
    } catch (_) {
      return 'Impossible de joindre le serveur';
    }
  }

  static Future<String?> payer({
    required int commandeId,
    required String methode,
    String? telephone,
  }) async {
    try {
      final r = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/commandes/$commandeId/paiement'),
            headers: _h,
            body: jsonEncode({
              'methode': methode,
              if (telephone != null && telephone.isNotEmpty)
                'telephone': telephone,
            }),
          )
          .timeout(const Duration(seconds: 20));
      return r.statusCode == 201 ? null : _erreur(r);
    } catch (_) {
      return 'Impossible de joindre le serveur';
    }
  }

  static String _erreur(http.Response r) {
    if (r.statusCode == 401) {
      AuthService.instance.logout();
      return 'Session expirée';
    }
    if (r.statusCode == 422) {
      final errors = jsonDecode(r.body)['errors'] as Map<String, dynamic>;
      return errors.values.first[0].toString();
    }
    return 'Erreur serveur (${r.statusCode})';
  }
}
