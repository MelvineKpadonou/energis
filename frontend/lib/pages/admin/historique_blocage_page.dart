import 'package:flutter/material.dart';
import '../../services/admin_service.dart';

class HistoriqueBlocagePage extends StatefulWidget {
  const HistoriqueBlocagePage({super.key});

  @override
  State<HistoriqueBlocagePage> createState() => _HistoriqueBlocagePageState();
}

class _HistoriqueBlocagePageState extends State<HistoriqueBlocagePage> {
  late Future<List<Map<String, dynamic>>> _historique;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  void _charger() {
    setState(() {
      _historique = AdminService.historiqueBlocage();
    });
  }

  Future<void> _basculer(int userId, bool estBloque) async {
    try {
      if (estBloque) {
        await AdminService.debloquerGerant(userId);
      } else {
        await AdminService.bloquerGerant(userId);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(estBloque ? 'Gérant débloqué' : 'Gérant bloqué')),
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
        title: const Text('Gestion des blocages'),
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
            return const Center(child: Text('Aucun gérant'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: liste.length,
            itemBuilder: (context, index) {
              final u = liste[index];
              final estBloque = u['est_bloque'] == true;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: estBloque ? Colors.red : Colors.green,
                    child: Icon(
                      estBloque ? Icons.lock : Icons.lock_open,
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
                        estBloque ? 'Bloqué' : 'Actif',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: estBloque ? Colors.red : Colors.green,
                        ),
                      ),
                    ],
                  ),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: estBloque ? Colors.green : Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _basculer(u['user_id'] as int, estBloque),
                    child: Text(estBloque ? 'Débloquer' : 'Bloquer'),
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