import 'package:flutter/material.dart';

import '../../models/gerant.dart';
import '../../services/auth_service.dart';
import '../../services/gerant_service.dart';
import 'historique_page.dart';
import 'produit_card.dart';
import 'saisie_dialog.dart';
import '../client/profil_page.dart';
import 'creer_station_page.dart';

class GerantHome extends StatefulWidget {
  const GerantHome({super.key});

  @override
  State<GerantHome> createState() => _GerantHomeState();
}

class _GerantHomeState extends State<GerantHome> {
  List<StationGerant> _stations = [];
  int _index = 0; // la station affichée
  bool _loading = true;
  bool _envoi = false;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    try {
      final stations = await GerantService.stations();
      if (!mounted) return;
      setState(() {
        _stations = stations;
        if (_index >= stations.length) _index = 0;
        _loading = false;
        _erreur = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _erreur = 'Impossible de charger vos stations';
        _loading = false;
      });
    }
  }

  Future<void> _ajouterStation() async {
    final cree = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CreerStationPage()),
    );
    if (cree == true) {
      await _charger();
      if (mounted) _message('Station créée');
    }
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  /// Exécute une modification, puis recharge l'écran
  Future<void> _enregistrer(Future<void> Function() action) async {
    setState(() => _envoi = true);
    try {
      await action();
      await _charger();
      if (mounted) _message('Enregistré');
    } catch (_) {
      if (mounted) _message("L'enregistrement a échoué");
    }
    if (mounted) setState(() => _envoi = false);
  }

  Future<void> _changerHoraires(StationGerant s) async {
    final valeurs = await demanderSaisie(
      context,
      titre: 'Horaires',
      champs: [Champ('Exemple : 06h - 22h', s.horaires ?? '')],
    );
    if (valeurs == null) return;
    await _enregistrer(() => GerantService.modifierHoraires(s.id, valeurs[0]));
  }

  Future<void> _changerPrix(ProduitGerant p) async {
    final valeurs = await demanderSaisie(
      context,
      titre: 'Prix - ${p.nom}',
      champs: [
        Champ('Prix en FCFA', p.prix?.toStringAsFixed(0) ?? '', nombre: true),
      ],
    );
    if (valeurs == null) return;
    await _enregistrer(
      () => GerantService.modifierPrix(p.id, lireNombre(valeurs[0])!),
    );
  }

  Future<void> _changerStock(ProduitGerant p) async {
    final valeurs = await demanderSaisie(
      context,
      titre: 'Stock - ${p.nom}',
      champs: [
        Champ(
          'Quantité (${p.unite})',
          p.quantite?.toStringAsFixed(0) ?? '',
          nombre: true,
        ),
        Champ(
          'Alerte en dessous de',
          p.seuil?.toStringAsFixed(0) ?? '',
          nombre: true,
        ),
      ],
    );
    if (valeurs == null) return;
    await _enregistrer(
      () => GerantService.modifierStock(
        p.id,
        lireNombre(valeurs[0])!,
        lireNombre(valeurs[1])!,
      ),
    );
  }

  Future<void> _livraison(ProduitGerant p) async {
    final valeurs = await demanderSaisie(
      context,
      titre: 'Livraison - ${p.nom}',
      champs: [Champ('Quantité reçue (${p.unite})', '', nombre: true)],
    );
    if (valeurs == null) return;
    final quantite = lireNombre(valeurs[0])!;
    if (quantite <= 0) {
      _message('La quantité doit être supérieure à 0');
      return;
    }
    await _enregistrer(() => GerantService.approvisionner(p.id, quantite));
  }

  Widget _contenu() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_erreur != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_erreur!),
            TextButton(onPressed: _charger, child: const Text('Réessayer')),
          ],
        ),
      );
    }
    if (_stations.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Aucune station liée à votre compte'),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _ajouterStation,
              icon: const Icon(Icons.add),
              label: const Text('Créer ma première station'),
            ),
          ],
        ),
      );
    }

    final station = _stations[_index];
    final alertes = station.produits.where((p) => p.enAlerte).toList();

    return RefreshIndicator(
      onRefresh: _charger,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_stations.length > 1) ...[
            Wrap(
              spacing: 8,
              children: [
                for (var i = 0; i < _stations.length; i++)
                  ChoiceChip(
                    label: Text(_stations[i].nom),
                    selected: i == _index,
                    onSelected: (_) => setState(() => _index = i),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          Card(
            child: ListTile(
              leading: const Icon(Icons.local_gas_station),
              title: Text(station.nom),
              subtitle: Text(
                '${station.adresse}\nHoraires : ${station.horaires ?? 'non renseignés'}',
              ),
              isThreeLine: true,
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                tooltip: 'Modifier les horaires',
                onPressed: _envoi ? null : () => _changerHoraires(station),
              ),
            ),
          ),
          if (alertes.isNotEmpty)
            Card(
              color: Colors.orange.shade100,
              child: ListTile(
                leading: const Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.deepOrange,
                ),
                title: const Text('Stock sous le seuil'),
                subtitle: Text(alertes.map((p) => p.nom).join(', ')),
              ),
            ),
          const SizedBox(height: 8),
          for (final p in station.produits)
            ProduitCard(
              produit: p,
              actif: !_envoi,
              onStatut: (statut) => _enregistrer(
                () => GerantService.modifierStatut(p.id, statut),
              ),
              onPrix: () => _changerPrix(p),
              onStock: () => _changerStock(p),
              onLivraison: () => _livraison(p),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Espace gérant'),
        actions: [
          if (_stations.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Ajouter une station',
              onPressed: _ajouterStation,
            ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Mon profil',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Historique',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => HistoriquePage(stationId: _stations[_index].id),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Se déconnecter',
            onPressed: AuthService.instance.logout,
          ),
        ],
      ),
      body: _contenu(),
    );
  }
}
