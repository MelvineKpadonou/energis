import 'package:flutter/material.dart';
import '../../models/station.dart';
import '../../services/signalement_service.dart';

class SignalementSheet extends StatefulWidget {
  final Station station;
  const SignalementSheet({super.key, required this.station});

  @override
  State<SignalementSheet> createState() => _SignalementSheetState();
}

class _SignalementSheetState extends State<SignalementSheet> {
  static const _types = {
    'information_fausse': 'Information incorrecte',
    'file_attente': 'Longue file d\'attente',
    'station_fermee': 'Station fermée',
    'autre': 'Autre',
  };

  final _description = TextEditingController();
  String _type = 'information_fausse';
  int? _produitId;
  bool _loading = false;
  String? _erreur;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _envoyer() async {
    setState(() {
      _loading = true;
      _erreur = null;
    });
    final erreur = await SignalementService.envoyer(
      stationId: widget.station.id,
      produitId: _produitId,
      type: _type,
      description: _description.text.trim(),
    );
    if (!mounted) return;
    if (erreur != null) {
      setState(() {
        _loading = false;
        _erreur = erreur;
      });
    } else {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Signaler un problème',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(widget.station.nom),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(
                  labelText: 'Type de problème',
                  border: OutlineInputBorder()),
              items: _types.entries
                  .map((e) =>
                      DropdownMenuItem(value: e.key, child: Text(e.value)))
                  .toList(),
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int?>(
              initialValue: _produitId,
              decoration: const InputDecoration(
                  labelText: 'Produit concerné (facultatif)',
                  border: OutlineInputBorder()),
              items: [
                const DropdownMenuItem<int?>(
                    value: null, child: Text('Non précisé')),
                ...widget.station.disponibilites.map((d) =>
                    DropdownMenuItem<int?>(
                        value: d.produit.id, child: Text(d.produit.nom))),
              ],
              onChanged: (v) => setState(() => _produitId = v),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _description,
              maxLines: 3,
              maxLength: 500,
              decoration: const InputDecoration(
                  labelText: 'Détails (facultatif)',
                  border: OutlineInputBorder()),
            ),
            if (_erreur != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_erreur!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _loading ? null : _envoyer,
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Envoyer le signalement'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}