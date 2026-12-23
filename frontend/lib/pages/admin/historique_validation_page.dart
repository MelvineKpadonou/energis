import 'package:flutter/material.dart';

import '../../services/admin_service.dart';

class HistoriqueValidationPage extends StatefulWidget {
  const HistoriqueValidationPage({super.key});

  @override
  State<HistoriqueValidationPage> createState()
      => _HistoriqueValidationPageState();
}

class _HistoriqueValidationPageState extends State<HistoriqueValidationPage>
    with SingleTickerProviderStateMixin {
  late final Future<List<Map<String, dynamic>>> _historique;
  bool _loading = true;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _historique = AdminService.historiqueValidation();
    _loading = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique validation'),
        automaticallyImplyLeading: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _erreur != null
              ? Center(child: Text(_erreur!))
              : FutureBuilder<List<Map<String, dynamic>>>(
                  future: _historique,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                          child: Text("Impossible de charger l'historique"));
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final historique = snapshot.data!;
                    if (historique.isEmpty) {
                      return const Center(child: Text('Aucune donnée de validation'));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: historique.length,
                      itemBuilder: (context, index) {
                        final u = historique[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(
                                (u['user_id'] ?? index).toString()[0],
                                style:
                                    TextStyle(color: Colors.white, fontSize: 12),
                              ),
                            ),
                            title: Text(
                              u['nom_complet'] ?? 'Inconnu',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w500),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Email: ${u['email'] ?? ''}',
                                  style:
                                      TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                                Text(
                                  'Validé: ${u['est_valide'] ? 'Oui' : 'Non'}',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color:
                                          u['est_valide']
                                              ? Colors.green
                                              : Colors.orange),
                                ),
                                if (u['nb_signalements'] != null)
                                  Text(
                                    'Signalements: ${u['nb_signalements']}',
                                    style:
                                        TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                              ],
                            ),
                            trailing: Text(
                              u['date_validation'] != null
                                  ? '${u['date_validation'].toString().split(' ')[0]}'
                                  : 'En attente',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600]),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}