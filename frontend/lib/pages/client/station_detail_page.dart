import 'package:flutter/material.dart';

import '../../models/station.dart';
import '../../services/station_service.dart';
import '../../widgets/station_card.dart';
import 'signalement_sheet.dart';
import 'avis_section.dart';
import 'commande_sheet.dart';

class StationDetailPage extends StatefulWidget {
  final int stationId;
  const StationDetailPage({super.key, required this.stationId});

  @override
  State<StationDetailPage> createState() => _StationDetailPageState();
}

class _StationDetailPageState extends State<StationDetailPage> {
  Station? _station;
  bool _loading = true;
  bool _enCours = false;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger({bool silencieux = false}) async {
    if (!silencieux) {
      setState(() {
        _loading = true;
        _erreur = null;
      });
    }
    try {
      final s = await StationService.station(widget.stationId);
      if (!mounted) return;
      setState(() {
        _station = s;
        _loading = false;
      });
    } catch (_) {
      if (!silencieux) {
        if (!mounted) return;
        setState(() {
          _erreur = 'Impossible de charger la station';
          _loading = false;
        });
      }
    }
  }

  Future<void> _basculerFavori() async {
    final s = _station;
    if (s == null || _enCours) return;
    setState(() => _enCours = true);
    try {
      if (s.estFavori) {
        await StationService.retirerFavori(s.id);
      } else {
        await StationService.ajouterFavori(s.id);
      }
      if (!mounted) return;
      setState(() {
        s.estFavori = !s.estFavori;
        _enCours = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _enCours = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Action impossible, réessaie')),
      );
    }
  }

  Future<void> _signaler(Station s) async {
    final envoye = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SignalementSheet(station: s),
    );
    if (envoye == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Merci, ton signalement a été envoyé')),
      );
    }
  }

  Future<void> _commander(Station s, Disponibilite gaz) async {
    final envoye = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => CommandeSheet(station: s, gaz: gaz),
    );
    if (envoye == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Commande envoyée, retrouve-la dans « Mes commandes »'),
        ),
      );
    }
  }

  String _date(DateTime? d) {
    if (d == null) return '';
    String deux(int n) => n.toString().padLeft(2, '0');
    return 'Mis à jour le ${deux(d.day)}/${deux(d.month)} à ${deux(d.hour)}:${deux(d.minute)}';
  }

  Widget _corps(Station s) {
    final gaz = s.disponibilites
        .where(
          (d) =>
              d.produit.nom == 'Gaz domestique' &&
              d.statut != 'rupture' &&
              d.prix != null,
        )
        .firstOrNull;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Icon(Icons.location_on_outlined),
            const SizedBox(width: 8),
            Expanded(child: Text(s.adresse)),
          ],
        ),
        if (s.horaires != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.schedule),
              const SizedBox(width: 8),
              Text(s.horaires!),
            ],
          ),
        ],
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.star, color: Colors.amber),
            const SizedBox(width: 8),
            Text(
              s.nbAvis > 0 && s.noteMoyenne != null
                  ? '${s.noteMoyenne!.toStringAsFixed(1)} / 5 (${s.nbAvis} avis)'
                  : 'Pas encore d\'avis',
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Disponibilités',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        for (final d in s.disponibilites)
          Card(
            child: ListTile(
              leading: Icon(
                infoStatut(d.statut).icone,
                color: infoStatut(d.statut).couleur,
              ),
              title: Text(d.produit.nom),
              subtitle: Text(
                [
                  infoStatut(d.statut).label,
                  _date(d.misAJour),
                ].where((t) => t.isNotEmpty).join('\n'),
              ),
              isThreeLine: d.misAJour != null,
              trailing: Text(
                d.prix != null ? '${d.prix!.toStringAsFixed(0)} F' : '',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        const SizedBox(height: 24),
        AvisSection(
          stationId: s.id,
          onChange: () => _charger(silencieux: true),
        ),
        if (gaz != null) ...[
          const SizedBox(height: 16),
          FilledButton.icon(
            icon: const Icon(Icons.local_fire_department_outlined),
            label: const Text('Commander du gaz'),
            onPressed: () => _commander(s, gaz),
          ),
        ],
        const SizedBox(height: 16),
        OutlinedButton.icon(
          icon: const Icon(Icons.flag_outlined),
          label: const Text('Signaler un problème'),
          onPressed: () => _signaler(s),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = _station;

    return Scaffold(
      appBar: AppBar(
        title: Text(s?.nom ?? 'Station'),
        actions: [
          if (s != null)
            IconButton(
              tooltip: s.estFavori
                  ? 'Retirer des favoris'
                  : 'Ajouter aux favoris',
              icon: Icon(
                s.estFavori ? Icons.favorite : Icons.favorite_border,
                color: s.estFavori ? Colors.red : null,
              ),
              onPressed: _basculerFavori,
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _erreur != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_erreur!),
                  TextButton(
                    onPressed: _charger,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            )
          : RefreshIndicator(onRefresh: _charger, child: _corps(s!)),
    );
  }
}
