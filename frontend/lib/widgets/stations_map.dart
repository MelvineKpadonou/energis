import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/station.dart';
import 'station_card.dart';

const _cotonou = LatLng(6.3703, 2.3912);



class StationsMap extends StatelessWidget {
  final List<Station> stations;
  final void Function(Station) onOpen;

  const StationsMap({super.key, required this.stations, required this.onOpen});

  void _resume(BuildContext context, Station s) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StationCard(
                station: s,
                onTap: () {
                  Navigator.pop(ctx);
                  onOpen(s);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legende() {
    Widget ligne(Color c, String t) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, size: 12, color: c),
            const SizedBox(width: 6),
            Text(t, style: const TextStyle(fontSize: 12)),
          ],
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ligne(Colors.green, 'Tout disponible'),
            ligne(Colors.orange, 'Disponibilité partielle'),
            ligne(Colors.red, 'Rupture totale'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final avecCoords = stations
        .where((s) => s.latitude != null && s.longitude != null)
        .toList();
    final points =
        avecCoords.map((s) => LatLng(s.latitude!, s.longitude!)).toList();

    final options = points.length > 1
        ? MapOptions(
            initialCameraFit: CameraFit.coordinates(
              coordinates: points,
              padding: const EdgeInsets.all(60),
            ),
          )
        : MapOptions(
            initialCenter: points.isNotEmpty ? points.first : _cotonou,
            initialZoom: points.isNotEmpty ? 15 : 12,
          );

    return Stack(
      children: [
        FlutterMap(
          options: options,
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              // Remplace par l'applicationId de ton projet
              // (android/app/build.gradle.kts)
              userAgentPackageName: 'com.example.frontend',
            ),
            MarkerLayer(
              markers: [
                for (final s in avecCoords)
                  Marker(
                    point: LatLng(s.latitude!, s.longitude!),
                    width: 44,
                    height: 44,
                    child: GestureDetector(
                      onTap: () => _resume(context, s),
                      child: Container(
                        decoration: BoxDecoration(
                          color: couleurStation(s),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: const [
                            BoxShadow(blurRadius: 4, color: Colors.black26)
                          ],
                        ),
                        child: const Icon(Icons.local_gas_station,
                            color: Colors.white, size: 22),
                      ),
                    ),
                  ),
              ],
            ),
            RichAttributionWidget(
              attributions: [
                TextSourceAttribution('© contributeurs OpenStreetMap'),
              ],
            ),
          ],
        ),
        Positioned(left: 12, bottom: 12, child: _legende()),
        if (points.isEmpty)
          const Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text('Aucune station à afficher sur la carte'),
              ),
            ),
          ),
      ],
    );
  }
}