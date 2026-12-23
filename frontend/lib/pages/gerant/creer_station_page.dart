import 'package:flutter/material.dart';

import '../../services/gerant_service.dart';

class CreerStationPage extends StatefulWidget {
  const CreerStationPage({super.key});

  @override
  State<CreerStationPage> createState() => _CreerStationPageState();
}

class _CreerStationPageState extends State<CreerStationPage> {
  final _formKey = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _adresse = TextEditingController();
  final _horaires = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();
  bool _envoi = false;

  @override
  void dispose() {
    _nom.dispose();
    _adresse.dispose();
    _horaires.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  double? _parseDouble(String s) {
    final t = s.trim().replaceAll(',', '.');
    if (t.isEmpty) return null;
    return double.tryParse(t);
  }

  Future<void> _soumettre() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _envoi = true);
    try {
      await GerantService.creerStation(
        nom: _nom.text.trim(),
        adresse: _adresse.text.trim(),
        horaires: _horaires.text.trim().isEmpty ? null : _horaires.text.trim(),
        latitude: _parseDouble(_latitude.text),
        longitude: _parseDouble(_longitude.text),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle station')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nom,
              decoration: const InputDecoration(
                labelText: 'Nom de la station',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _adresse,
              decoration: const InputDecoration(
                labelText: 'Adresse',
                border: OutlineInputBorder(),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _horaires,
              decoration: const InputDecoration(
                labelText: 'Horaires (optionnel)',
                hintText: 'Ex: 06h - 22h',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _latitude,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true, signed: true),
                    decoration: const InputDecoration(
                      labelText: 'Latitude',
                      hintText: 'Ex: 6.3654',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final t = v?.trim() ?? '';
                      if (t.isEmpty) return null;
                      final d = _parseDouble(t);
                      if (d == null || d < -90 || d > 90) {
                        return 'Entre -90 et 90';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _longitude,
                    keyboardType: const TextInputType.numberWithOptions(
                        decimal: true, signed: true),
                    decoration: const InputDecoration(
                      labelText: 'Longitude',
                      hintText: 'Ex: 2.4183',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final t = v?.trim() ?? '';
                      if (t.isEmpty) return null;
                      final d = _parseDouble(t);
                      if (d == null || d < -180 || d > 180) {
                        return 'Entre -180 et 180';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Coordonnées optionnelles. Elles servent à afficher la station sur la carte.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _envoi ? null : _soumettre,
              child: _envoi
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Créer la station'),
            ),
          ],
        ),
      ),
    );
  }
}