import 'package:flutter/material.dart';

import '../../services/admin_service.dart';

class HistoriqueBlocagePage extends StatefulWidget {
  const HistoriqueBlocagePage({super.key});

  @override
  State<HistoriqueBlocagePage> createState()
      => _HistoriqueBlocagePageState();
}

class _HistoriqueBlocagePageState extends
    State<HistoriqueBlocagePage> with SingleTickerProviderStateMixin {
  late final Future<List<Map<String, dynamic>>> _historique;
  bool _loading = true;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _historique = AdminService.historiqueBlocage();
    _loading = false;
  }

  String _formatDate(dynamic? date) {
    if (date == null) return 'N/A';
    try {
      final dt = DateTime.parse(date.toString());
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return date.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique blocage'),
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
                      return const Center(
                          child: Text('Aucun utilisateur en attente de validation'));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: historique.length,
                      itemBuilder: (context, index) {
                        final u = historique[index];
                        final estBloque = !u['est_valide'] ?? true;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  estBloque ? Colors.red : Colors.green,
                              child: Icon(
                                estBloque ? Icons.lock : Icons.check_circle,
                                color: Colors.white,
                              ),
                            ),
                            title: Text(u['nom_complet'] ?? 'Inconnu'),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Email: ${u['email'] ?? ''}',
                                  style:
                                      TextStyle(fontSize: 12, color: Colors.grey[600]),
                                ),
                                Row(
                                  children: [
                                    const Text(
                                      'Bloqué: ',
                                      style:
                                          TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                    ),
                                    Text(
                                      estBloque ? 'Oui' : 'Non',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: estBloque ? Colors.red : Colors.green,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'Inscription: ${_formatDate(u['date_inscription'])}',
                                  style:
                                      TextStyle(fontSize: 12, color: Colors.grey[600]),
                                ),
                                if (u['date_validation'] != null)
                                  Text(
                                    'Modifié: ${_formatDate(u['date_validation'])}',
                                    style:
                                        TextStyle(fontSize: 12, color: Colors.grey[600]),
                                  ),
                              ],
                            ),
                            trailing: Text(
                              'ID: ${u['user_id']}',
                              style: TextStyle(fontSize: 12, color: Colors.grey[400]),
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