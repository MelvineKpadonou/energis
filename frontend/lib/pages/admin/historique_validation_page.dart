import 'package:flutter/material.dart';
import '../../services/admin_service.dart';

class HistoriqueValidationPage extends StatefulWidget {
  const HistoriqueValidationPage({super.key});

  @override
  State<HistoriqueValidationPage> createState() => _HistoriqueValidationPageState();
}

class _HistoriqueValidationPageState extends State<HistoriqueValidationPage> {
  late Future<List<Map<String, dynamic>>> _historique;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  void _charger() {
    setState(() {
      _historique = AdminService.historiqueValidation();
    });
  }

  Future<void> _valider(int userId) async {
    try {
      await AdminService.validerGerant(userId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gérant validé')),
      );
      _charger();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gérants à valider'),
        automaticallyImplyLeading: false,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _historique,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final liste = snapshot.data!;
          if (liste.isEmpty) {
            return const Center(child: Text('Aucun gérant en attente de validation'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: liste.length,
            itemBuilder: (context, index) {
              final u = liste[index];
              final estValide = u['est_valide'] == true;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: estValide ? Colors.green : Colors.orange,
                    child: Icon(
                      estValide ? Icons.check : Icons.hourglass_empty,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    u['nom_complet'] ?? 'Inconnu',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(u['email'] ?? '', style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(
                        estValide ? 'Validé' : 'En attente',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: estValide ? Colors.green : Colors.orange,
                        ),
                      ),
                      if (u['nb_signalements'] != null)
                        Text(
                          'Signalements: ${u['nb_signalements']}',
                          style: const TextStyle(fontSize: 12),
                        ),
                    ],
                  ),
                  trailing: estValide
                      ? const Icon(Icons.verified, color: Colors.green)
                      : ElevatedButton(
                          onPressed: () => _valider(u['user_id'] as int),
                          child: const Text('Valider'),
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