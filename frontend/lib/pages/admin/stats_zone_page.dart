import 'package:flutter/material.dart';

import '../../services/admin_service.dart';

class StatistiqueZonePage extends StatefulWidget {
  const StatistiqueZonePage({super.key});

  @override
  State<StatistiqueZonePage> createState() => _StatistiqueZonePageState();
}

class _StatistiqueZonePageState extends State<StatistiqueZonePage>
    with SingleTickerProviderStateMixin {
  late final Future<Map<String, dynamic>> _statistiques;
  bool _loading = true;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _statistiques = AdminService.statistiquesZone();
    _loading = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques par zone'),
        automaticallyImplyLeading: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _erreur != null
              ? Center(child: Text(_erreur!))
              : FutureBuilder<Map<String, dynamic>>(
                  future: _statistiques,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(child: Text('Erreur: ${snapshot.error}'));
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final data = snapshot.data!;
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _statCard(
                            'Stations totales',
                            data['total_stations'] ?? 0,
                            Icons.local_gas_station,
                          ),
                          const SizedBox(height: 16),
                          _statCard(
                            'Avis totaux',
                            data['total_avis'] ?? 0,
                            Icons.feedback,
                          ),
                          const SizedBox(height: 16),
                          _statCard(
                            'Signalements totaux',
                            data['total_signalements'] ?? 0,
                            Icons.flag,
                          ),
                          const SizedBox(height: 16),
                          _statCard(
                            'Favoris totaux',
                            data['total_favoris'] ?? 0,
                            Icons.favorite,
                          ),
                          const SizedBox(height: 16),
                          _statCard(
                            'Commandes totales',
                            data['total_commandes'] ?? 0,
                            Icons.shopping_cart,
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }

  Widget _statCard(String label, int value, IconData icon) {
    final color = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}