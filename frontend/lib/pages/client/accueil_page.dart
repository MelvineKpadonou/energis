import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/app_user.dart';
import '../../models/station.dart';
import '../../services/auth_service.dart';
import '../../services/station_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/station_card.dart';
import '../../widgets/stations_map.dart';
import 'station_detail_page.dart';

class AccueilPage extends StatefulWidget {
  const AccueilPage({super.key});
  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  final _recherche = TextEditingController();
  Timer? _debounce;
  List<Produit> _produits = [];
  List<Station> _stations = [];
  int? _produitId;
  bool _dispoSeulement = false;
  bool _carte = false;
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

  Future<void> _ouvrir(Station s) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => StationDetailPage(stationId: s.id)),
    );
    _charger();
  }

  Widget _chip(String label, bool selectionne, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selectionne,
        showCheckmark: false,
        backgroundColor: Colors.white,
        selectedColor: AppTheme.vert,
        labelStyle: TextStyle(
          color: selectionne ? Colors.white : AppTheme.vertFonce,
          fontWeight: FontWeight.w600,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }

  Widget _entete() {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        decoration: const BoxDecoration(
          gradient: AppTheme.degrade,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              ValueListenableBuilder<AppUser?>(
                valueListenable: AuthService.instance.user,
                builder: (_, u, __) => Text(
                  'Bonjour, ${u?.prenom ?? ''} 👋',
                  style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white),
                ),
              ),
              const SizedBox(height: 4),
              const Text('Où fais-tu le plein aujourd\'hui ?',
                  style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 16),
              TextField(
                controller: _recherche,
                onChanged: _surRecherche,
                decoration: InputDecoration(
                  hintText: 'Rechercher une station ou un quartier',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      itemCount: _stations.length,
      itemBuilder: (_, i) => StationCard(
        station: _stations[i],
        onTap: () => _ouvrir(_stations[i]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _entete(),
          const SizedBox(height: 12),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _chip('Tous', _produitId == null, () => _choisirProduit(null)),
                for (final p in _produits)
                  _chip(p.nom, _produitId == p.id, () => _choisirProduit(p.id)),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                Text(
                  _loading
                      ? 'Chargement…'
                      : '${_stations.length} station${_stations.length > 1 ? 's' : ''}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                      visualDensity: VisualDensity.compact),
                  segments: const [
                    ButtonSegment(
                        value: false,
                        icon: Icon(Icons.view_list_outlined),
                        label: Text('Liste')),
                    ButtonSegment(
                        value: true,
                        icon: Icon(Icons.map_outlined),
                        label: Text('Carte')),
                  ],
                  selected: {_carte},
                  onSelectionChanged: (s) => setState(() => _carte = s.first),
                ),
              ],
            ),
          ),
          Expanded(
            child: _carte && !_loading && _erreur == null
                ? StationsMap(
                    key: ValueKey(_stations.map((s) => s.id).join(',')),
                    stations: _stations,
                    onOpen: _ouvrir,
                  )
                : RefreshIndicator(onRefresh: _charger, child: _contenu()),
          ),
        ],
      ),
    );
  }
}