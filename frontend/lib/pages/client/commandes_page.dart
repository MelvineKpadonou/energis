import 'package:flutter/material.dart';

import '../../models/commande.dart';
import '../../services/commande_service.dart';
import 'paiement_sheet.dart';

({Color couleur, String label}) _infoStatut(String statut) {
  switch (statut) {
    case 'acceptee':
      return (couleur: Colors.blue, label: 'Acceptée');
    case 'prete':
      return (couleur: Colors.teal, label: 'Prête');
    case 'livree':
      return (couleur: Colors.green, label: 'Livrée');
    case 'annulee':
      return (couleur: Colors.red, label: 'Annulée');
    default:
      return (couleur: Colors.orange, label: 'En attente');
  }
}

class CommandesPage extends StatefulWidget {
  const CommandesPage({super.key});
  @override
  State<CommandesPage> createState() => _CommandesPageState();
}

class _CommandesPageState extends State<CommandesPage> {
  List<Commande> _commandes = [];
  bool _loading = true;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    setState(() {
      _loading = true;
      _erreur = null;
    });
    try {
      final c = await CommandeService.liste();
      if (!mounted) return;
      setState(() {
        _commandes = c;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _erreur = 'Impossible de charger tes commandes';
        _loading = false;
      });
    }
  }

  Future<void> _annuler(Commande c) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Annuler cette commande ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Non'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Oui, annuler'),
          ),
        ],
      ),
    );
    if (confirme != true) return;

    final erreur = await CommandeService.annuler(c.id);
    if (!mounted) return;
    if (erreur != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(erreur)));
    }
    _charger();
  }

  Future<void> _payer(Commande c) async {
    final methode = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => PaiementSheet(commande: c),
    );
    if (methode == null || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          methode == 'especes'
              ? 'Paiement en espèces enregistré : tu régleras à la livraison'
              : 'Paiement effectué, merci !',
        ),
      ),
    );
    _charger();
  }

  String _date(DateTime? d) {
    if (d == null) return '';
    String deux(int n) => n.toString().padLeft(2, '0');
    return '${deux(d.day)}/${deux(d.month)}/${d.year} à ${deux(d.hour)}:${deux(d.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    Widget corps;
    if (_loading) {
      corps = const Center(child: CircularProgressIndicator());
    } else if (_erreur != null) {
      corps = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_erreur!),
            TextButton(onPressed: _charger, child: const Text('Réessayer')),
          ],
        ),
      );
    } else if (_commandes.isEmpty) {
      corps = ListView(
        children: const [
          SizedBox(height: 80),
          Center(child: Text('Tu n\'as encore passé aucune commande')),
        ],
      );
    } else {
      corps = ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _commandes.length,
        itemBuilder: (_, i) {
          final c = _commandes[i];
          final info = _infoStatut(c.statut);
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          c.stationNom,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Chip(
                        label: Text(
                          info.label,
                          style: TextStyle(color: info.couleur),
                        ),
                        backgroundColor: info.couleur.withValues(alpha: 0.12),
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                  Text('${c.quantite} × bouteille ${c.typeBouteille}'),
                  Text(
                    'Total : ${c.montantTotal.toStringAsFixed(0)} F'
                    '${c.paye
                        ? ' · Payée'
                        : c.paiementEnAttente
                        ? ' · À régler à la livraison'
                        : ''}',
                  ),
                  Text(
                    _date(c.date),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (c.statut == 'en_attente' && !c.paye)
                        TextButton(
                          onPressed: () => _annuler(c),
                          child: const Text('Annuler'),
                        ),
                      if (c.statut != 'annulee' &&
                          !c.paye &&
                          !c.paiementEnAttente)
                        FilledButton(
                          onPressed: () => _payer(c),
                          child: const Text('Payer'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Mes commandes')),
      body: RefreshIndicator(onRefresh: _charger, child: corps),
    );
  }
}
