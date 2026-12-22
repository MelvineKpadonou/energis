import 'package:flutter/material.dart';

import '../../models/gerant.dart';
import '../../widgets/station_card.dart'; // pour infoStatut (couleurs)

class ProduitCard extends StatelessWidget {
  final ProduitGerant produit;
  final bool actif;
  final void Function(String statut) onStatut;
  final VoidCallback onPrix;
  final VoidCallback onStock;
  final VoidCallback onLivraison;

  const ProduitCard({
    super.key,
    required this.produit,
    required this.actif,
    required this.onStatut,
    required this.onPrix,
    required this.onStock,
    required this.onLivraison,
  });

  @override
  Widget build(BuildContext context) {
    final prix = produit.prix == null
        ? 'Prix non renseigné'
        : '${produit.prix!.toStringAsFixed(0)} F';
    final stock = produit.quantite == null
        ? 'Stock non renseigné'
        : 'Stock : ${produit.quantite!.toStringAsFixed(0)} ${produit.unite}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(produit.nom, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('$prix  |  $stock'),
            const SizedBox(height: 12),
            // Un clic sur un bouton = nouveau statut
            Wrap(
              spacing: 8,
              children: [
                for (final s in ['disponible', 'stock_faible', 'rupture'])
                  ChoiceChip(
                    label: Text(infoStatut(s).label),
                    avatar: Icon(infoStatut(s).icone,
                        color: infoStatut(s).couleur, size: 18),
                    showCheckmark: false,
                    selected: produit.statut == s,
                    selectedColor:
                        infoStatut(s).couleur.withValues(alpha: 0.25),
                    onSelected: actif ? (_) => onStatut(s) : null,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                    onPressed: actif ? onPrix : null,
                    child: const Text('Prix')),
                TextButton(
                    onPressed: actif ? onStock : null,
                    child: const Text('Stock')),
                TextButton(
                    onPressed: actif ? onLivraison : null,
                    child: const Text('Livraison')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
