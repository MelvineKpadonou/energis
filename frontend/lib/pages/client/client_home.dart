import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/station.dart';
import '../../services/auth_service.dart';
import '../../services/station_service.dart';
import '../../widgets/station_card.dart';
import 'favoris_page.dart';
import 'station_detail_page.dart';
import 'commandes_page.dart';
import 'profil_page.dart';

class ClientHome extends StatefulWidget {
  const ClientHome({super.key});
  @override
  State<ClientHome> createState() => _ClientHomeState();
}

class _ClientHomeState extends State<ClientHome> {
  final _recherche = TextEditingController();
  Timer? _debounce;
  List<Produit> _produits = [];
  List<Station> _stations = [];
  int? _produitId;
  bool _dispoSeulement = false;
  bool _loading = true;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _recherche.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    try {
      _produits = await StationService.produits();
    } catch (_) {}
    await _charger();
  }

  Future<void> _charger() async {
    setState(() {
      _loading = true;
      _erreur = null;
    });
    try {
      final s = await StationService.stations(
        q: _recherche.text.trim(),
        produitId: _produitId,
        disponibleSeulement: _dispoSeulement,
      );
      if (!mounted) return;
      setState(() {
        _stations = s;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _erreur = 'Impossible de charger les stations';
        _loading = false;
      });
    }
  }

  void _surRecherche(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _charger);
  }

  void _choisirProduit(int? id) {
    setState(() {
      _produitId = id;
      if (id == null) _dispoSeulement = false;
    });
    _charger();
  }

  Widget _contenu() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_erreur != null) {
      return ListView(
        children: [
          const SizedBox(height: 80),
          Center(child: Text(_erreur!)),
          TextButton(onPressed: _charger, child: const Text('Réessayer')),
        ],
      );
    }
    if (_stations.isEmpty) {
      return ListView(
        children: const [
          SizedBox(height: 80),
          Center(child: Text('Aucune station trouvée')),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: _stations.length,
      itemBuilder: (_, i) => StationCard(
        station: _stations[i],
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => StationDetailPage(stationId: _stations[i].id),
            ),
          );
          _charger();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prenom = AuthService.instance.user.value?.prenom ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text('Bonjour $prenom'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined),
            tooltip: 'Mes commandes',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CommandesPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            tooltip: 'Mes favoris',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FavorisPage()),
              );
              _charger();
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Mon profil',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfilPage()),
              );
              if (mounted) setState(() {}); // rafraîchit « Bonjour prénom »
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _recherche,
              onChanged: _surRecherche,
              decoration: const InputDecoration(
                hintText: 'Rechercher une station ou un quartier',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('Tous'),
                    selected: _produitId == null,
                    onSelected: (_) => _choisirProduit(null),
                  ),
                ),
                for (final p in _produits)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(p.nom),
                      selected: _produitId == p.id,
                      onSelected: (_) => _choisirProduit(p.id),
                    ),
                  ),
              ],
            ),
          ),
          if (_produitId != null)
            SwitchListTile(
              dense: true,
              title: const Text('Disponible uniquement'),
              value: _dispoSeulement,
              onChanged: (v) {
                setState(() => _dispoSeulement = v);
                _charger();
              },
            ),
          Expanded(
            child: RefreshIndicator(onRefresh: _charger, child: _contenu()),
          ),
        ],
      ),
    );
  }
}
