import 'package:flutter/material.dart';
import '../../models/station.dart';
import '../../services/commande_service.dart';

class CommandeSheet extends StatefulWidget {
  final Station station;
  final Disponibilite gaz;
  const CommandeSheet({super.key, required this.station, required this.gaz});

  @override
  State<CommandeSheet> createState() => _CommandeSheetState();
}

class _CommandeSheetState extends State<CommandeSheet> {
  String _type = '12kg';
  int _quantite = 1;
  bool _loading = false;
  String? _erreur;

  double get _total => (widget.gaz.prix ?? 0) * _quantite;

  Future<void> _envoyer() async {
    setState(() {
      _loading = true;
      _erreur = null;
    });
    final erreur = await CommandeService.commander(
      stationId: widget.station.id,
      typeBouteille: _type,
      quantite: _quantite,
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
    final prix = widget.gaz.prix ?? 0;

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Commander du gaz',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(widget.station.nom),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: '6kg', label: Text('6 kg')),
                ButtonSegment(value: '12kg', label: Text('12 kg')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Quantité'),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed:
                      _quantite > 1 ? () => setState(() => _quantite--) : null,
                ),
                Text('$_quantite',
                    style: Theme.of(context).textTheme.titleMedium),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed:
                      _quantite < 10 ? () => setState(() => _quantite++) : null,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Prix par bouteille : ${prix.toStringAsFixed(0)} F'),
            const SizedBox(height: 4),
            Text('Total : ${_total.toStringAsFixed(0)} F',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            if (_erreur != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(_erreur!,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error)),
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
                    : const Text('Envoyer la commande'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}