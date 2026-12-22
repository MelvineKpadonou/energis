import 'package:flutter/material.dart';
import '../../models/station.dart';
import '../../services/station_service.dart';
import '../../widgets/station_card.dart';
import 'station_detail_page.dart';

class FavorisPage extends StatefulWidget {
  const FavorisPage({super.key});
  @override
  State<FavorisPage> createState() => _FavorisPageState();
}

class _FavorisPageState extends State<FavorisPage> {
  List<Station> _stations = [];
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
      final s = await StationService.favoris();
      if (!mounted) return;
      setState(() {
        _stations = s;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _erreur = 'Impossible de charger tes favoris';
        _loading = false;
      });
    }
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
    } else if (_stations.isEmpty) {
      corps = const Center(child: Text('Aucune station en favori pour l\'instant'));
    } else {
      corps = ListView.builder(
        padding: const EdgeInsets.all(16),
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

    return Scaffold(
      appBar: AppBar(title: const Text('Mes favoris')),
      body: RefreshIndicator(onRefresh: _charger, child: corps),
    );
  }
}