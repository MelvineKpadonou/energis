import 'package:flutter/material.dart';

import '../../models/gerant.dart';
import '../../services/gerant_service.dart';
import '../../widgets/station_card.dart';

class HistoriquePage extends StatefulWidget {
  final int stationId;

  const HistoriquePage({super.key, required this.stationId});

  @override
  State<HistoriquePage> createState() => _HistoriquePageState();
}

class _HistoriquePageState extends State<HistoriquePage> {
  late final Future<Historique> _historique =
      GerantService.historique(widget.stationId);

  // 22/12/2026 à 23:05
  String _date(DateTime? d) {
    if (d == null) return '';
    String deux(int n) => n.toString().padLeft(2, '0');
    return '${deux(d.day)}/${deux(d.month)}/${d.year} à ${deux(d.hour)}:${deux(d.minute)}';
  }

  Widget _liste(List<Widget> lignes) {
    if (lignes.isEmpty) {
      return const Center(child: Text("Rien pour l'instant"));
    }
    return ListView(children: lignes);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Historique'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Statuts'), Tab(text: 'Livraisons')],
          ),
        ),
        body: FutureBuilder<Historique>(
          future: _historique,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                  child: Text("Impossible de charger l'historique"));
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final h = snapshot.data!;
            return TabBarView(
              children: [
                _liste([
                  for (final c in h.changements)
                    ListTile(
                      leading: Icon(infoStatut(c.nouveau).icone,
                          color: infoStatut(c.nouveau).couleur),
                      title: Text(
                          '${c.produit} : ${infoStatut(c.ancien).label} → ${infoStatut(c.nouveau).label}'),
                      subtitle: Text(_date(c.date)),
                    ),
                ]),
                _liste([
                  for (final l in h.livraisons)
                    ListTile(
                      leading: const Icon(Icons.local_shipping),
                      title: Text(
                          '${l.produit} : + ${l.quantite.toStringAsFixed(0)}'),
                      subtitle: Text(_date(l.date)),
                    ),
                ]),
              ],
            );
          },
        ),
      ),
    );
  }
}
