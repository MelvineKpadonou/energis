import 'package:flutter/material.dart';
import '../models/station.dart';

({Color couleur, String label, IconData icone}) infoStatut(String statut) {
  switch (statut) {
    case 'disponible':
      return (
        couleur: Colors.green,
        label: 'Disponible',
        icone: Icons.check_circle
      );
    case 'stock_faible':
      return (
        couleur: Colors.orange,
        label: 'Stock faible',
        icone: Icons.warning_amber_rounded
      );
    default:
      return (couleur: Colors.red, label: 'Rupture', icone: Icons.cancel);
  }
}

/// Couleur globale d'une station selon la disponibilité de ses produits.
Color couleurStation(Station s) {
  if (s.disponibilites.isEmpty) return Colors.grey;
  if (s.disponibilites.every((d) => d.statut == 'rupture')) return Colors.red;
  if (s.disponibilites.any((d) => d.statut != 'disponible')) {
    return Colors.orange;
  }
  return Colors.green;
}

class StationCard extends StatelessWidget {
  final Station station;
  final VoidCallback? onTap;

  const StationCard({super.key, required this.station, this.onTap});

  Widget _puce(Disponibilite d) {
    final info = infoStatut(d.statut);
    final prix = d.prix != null ? ' · ${d.prix!.toStringAsFixed(0)} F' : '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: info.couleur.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(info.icone, size: 15, color: info.couleur),
          const SizedBox(width: 6),
          Text('${d.produit.nom}$prix',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: info.couleur)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final couleur = couleurStation(station);
    final discret = Theme.of(context).colorScheme.onSurfaceVariant;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: couleur),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: couleur.withValues(alpha: 0.12),
                            child: Icon(Icons.local_gas_station,
                                color: couleur, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  station.nom,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                Text(station.adresse,
                                    style: TextStyle(
                                        color: discret, fontSize: 13)),
                              ],
                            ),
                          ),
                          if (station.estFavori)
                            const Padding(
                              padding: EdgeInsets.only(left: 6),
                              child: Icon(Icons.favorite,
                                  size: 18, color: Colors.red),
                            ),
                          if (station.nbAvis > 0 && station.noteMoyenne != null)
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.amber.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.star,
                                      size: 14, color: Colors.amber),
                                  const SizedBox(width: 2),
                                  Text(
                                    station.noteMoyenne!.toStringAsFixed(1),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      if (station.horaires != null) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(Icons.schedule, size: 16, color: discret),
                            const SizedBox(width: 6),
                            Text(station.horaires!,
                                style:
                                    TextStyle(color: discret, fontSize: 13)),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: station.disponibilites.map(_puce).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}