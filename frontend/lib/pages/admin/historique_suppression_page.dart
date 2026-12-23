import 'package:flutter/material.dart';

import '../../services/admin_service.dart';

class HistoriqueSuppressionPage extends StatefulWidget {
  const HistoriqueSuppressionPage({super.key});

  @override
  State<HistoriqueSuppressionPage> createState()
      => _HistoriqueSuppressionPageState();
}

class _HistoriqueSuppressionPageState extends
    State<HistoriqueSuppressionPage> with SingleTickerProviderStateMixin {
  late final Future<Map<String, dynamic>> _historique;
  bool _loading = true;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _historique = AdminService.historiqueSuppression();
    _loading = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique suppression'),
        automaticallyImplyLeading: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _erreur != null
              ? Center(child: Text(_erreur!))
              : FutureBuilder<Map<String, dynamic>>(
                  future: _historique,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                          child: Text("Impossible de charger l'historique"));
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final data = snapshot.data!;
                    final evenements = data['evenements'] as List<dynamic>? ??
                        [];
                    final total = data['total_destructions'] as int? ?? 0;

                    if (evenements.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.delete_outline,
                                size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            const Text('Aucune suppression enregistrée'),
                            const SizedBox(height: 8),
                            Text(
                              'Total des actions de suppression : $total',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: evenements.length,
                      itemBuilder: (context, index) {
                        final e = evenements[index];
                        final type = e['type'] ?? 'inconnu';
                        final userId = e['user_id'] ?? 'inconnu';
                        final date = e['date'] ?? '';

                        IconData icone;
                        Color couleur;
                        String label;

                        if (type == 'signalement') {
                          icone = Icons.flag;
                          couleur = Colors.orange;
                          label = 'Signalement';
                        } else if (type == 'favori') {
                          icone = Icons.favorite_outlined;
                          couleur = Colors.pink;
                          label = 'Favori retiré';
                        } else {
                          icone = Icons.delete;
                          couleur = Colors.red;
                          label = 'Suppression';
                        }

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: Icon(icone, color: couleur),
                            title: Text(label),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Utilisateur ID: $userId',
                                  style:
                                      TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                                Text(
                                  'Date: ${_formaterDate(date)}',
                                  style:
                                      TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                            trailing: Text(
                              'Total: $total',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }

  String _formaterDate(String date) {
    if (date.isEmpty) return 'N/A';
    try {
      final dt = DateTime.parse(date);
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return date;
    }
  }
}