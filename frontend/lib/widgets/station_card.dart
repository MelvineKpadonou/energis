import 'package:flutter/material.dart';

import '../models/station.dart';

({Color couleur, String label, IconData icone}) infoStatut(String statut) {
  switch (statut) {
    case 'disponible':
      return (
        couleur: Colors.green,
        label: 'Disponible',
        icone: Icons.check_circle,
      );
    case 'stock_faible':
      return (
        couleur: Colors.orange,
        label: 'Stock faible',
        icone: Icons.warning_amber_rounded,
      );
    default:
      return (couleur: Colors.red, label: 'Rupture', icone: Icons.cancel);
  }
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
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(info.icone, size: 16, color: info.couleur),
          const SizedBox(width: 6),
          Text(
            '${d.produit.nom}$prix',
            style: TextStyle(fontSize: 12, color: info.couleur),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      station.nom,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (station.nbAvis > 0 && station.noteMoyenne != null) ...[
                    const Icon(Icons.star, size: 18, color: Colors.amber),
                    const SizedBox(width: 2),
                    Text(station.noteMoyenne!.toStringAsFixed(1)),
                  ],
                  if (station.estFavori)
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Icon(Icons.favorite, size: 18, color: Colors.red),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 16),
                  const SizedBox(width: 4),
                  Expanded(child: Text(station.adresse)),
                ],
              ),
              if (station.horaires != null) ...[
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.schedule, size: 16),
                    const SizedBox(width: 4),
                    Text(station.horaires!),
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
    );
  }
}
