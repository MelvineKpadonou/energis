import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'auth_service.dart';

class SignalementService {
  /// Retourne null si tout va bien, sinon un message d'erreur.
  static Future<String?> envoyer({
    required int stationId,
    int? produitId,
    required String type,
    String? description,
  }) async {
    try {
      final r = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/signalements'),
            headers: AuthService.instance.headers,
            body: jsonEncode({
              'station_id': stationId,
              if (produitId != null) 'produit_id': produitId,
              'type': type,
              if (description != null && description.isNotEmpty)
                'description': description,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (r.statusCode == 201) return null;
      if (r.statusCode == 401) {
        AuthService.instance.logout();
        return 'Session expirée';
      }
      if (r.statusCode == 422) {
        final errors = jsonDecode(r.body)['errors'] as Map<String, dynamic>;
        return errors.values.first[0].toString();
      }
      if (r.statusCode == 429) {
        return 'Trop de signalements, réessaie dans une minute';
      }
      return 'Erreur serveur (${r.statusCode})';
    } catch (_) {
      return 'Impossible de joindre le serveur';
    }
  }
}