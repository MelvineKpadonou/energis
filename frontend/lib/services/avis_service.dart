import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/avis.dart';
import 'auth_service.dart';

class AvisService {
  static Map<String, String> get _h => AuthService.instance.headers;

  static Uri _uri(int stationId) =>
      Uri.parse('${ApiConfig.baseUrl}/stations/$stationId/avis');

  static Future<AvisResume> liste(int stationId) async {
    final r = await http
        .get(_uri(stationId), headers: _h)
        .timeout(const Duration(seconds: 15));
    if (r.statusCode == 401) {
      AuthService.instance.logout();
      throw Exception('Session expirée');
    }
    if (r.statusCode != 200) throw Exception('Erreur serveur (${r.statusCode})');
    return AvisResume.fromJson(jsonDecode(r.body));
  }

  /// Retourne null si tout va bien, sinon un message d'erreur.
  static Future<String?> envoyer(
      int stationId, int note, String? commentaire) async {
    try {
      final r = await http
          .post(
            _uri(stationId),
            headers: _h,
            body: jsonEncode({
              'note': note,
              if (commentaire != null && commentaire.isNotEmpty)
                'commentaire': commentaire,
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (r.statusCode == 200 || r.statusCode == 201) return null;
      return _erreur(r);
    } catch (_) {
      return 'Impossible de joindre le serveur';
    }
  }

  static Future<String?> supprimer(int stationId) async {
    try {
      final r = await http
          .delete(_uri(stationId), headers: _h)
          .timeout(const Duration(seconds: 15));
      if (r.statusCode == 200) return null;
      return _erreur(r);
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