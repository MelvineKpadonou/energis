import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/commande.dart';
import '../../services/commande_service.dart';

class PaiementSheet extends StatefulWidget {
  final Commande commande;
  const PaiementSheet({super.key, required this.commande});

  @override
  State<PaiementSheet> createState() => _PaiementSheetState();
}

class _PaiementSheetState extends State<PaiementSheet> {
  static const _methodes = {
    'mtn_momo': 'MTN MoMo',
    'moov_money': 'Moov Money',
    'celtiis_cash': 'Celtiis Cash',
    'especes': 'Espèces à la livraison',
  };

  final _telephone = TextEditingController();
  String _methode = 'mtn_momo';
  bool _loading = false;
  String? _erreur;

  bool get _especes => _methode == 'especes';

  @override
  void dispose() {
    _telephone.dispose();
    super.dispose();
  }

  Future<void> _payer() async {
    final tel = _telephone.text.trim();
    if (!_especes && (tel.length < 8 || tel.length > 10)) {
      setState(() => _erreur = 'Entre un numéro valide (8 à 10 chiffres)');
      return;
    }
    setState(() {
      _loading = true;
      _erreur = null;
    });
    final erreur = await CommandeService.payer(
      commandeId: widget.commande.id,
      methode: _methode,
      telephone: _especes ? null : tel,
    );
    if (!mounted) return;
    if (erreur != null) {
      setState(() {
        _loading = false;
        _erreur = erreur;
      });
    } else {
      Navigator.pop(context, _methode); // la page affiche le message adapté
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
            Text('Payer ma commande',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
                '${widget.commande.stationNom} · ${widget.commande.montantTotal.toStringAsFixed(0)} F'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _methodes.entries
                  .map((e) => ChoiceChip(
                        label: Text(e.value),
                        selected: _methode == e.key,
                        onSelected: (_) => setState(() {
                          _methode = e.key;
                          _erreur = null;
                        }),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 16),
            if (_especes)
              const Text('Tu régleras le montant au moment de la livraison.')
            else
              TextField(
                controller: _telephone,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Numéro Mobile Money',
                  border: OutlineInputBorder(),
                ),
              ),
            Text(
              'Paiement simulé : aucun argent n\'est débité. '
              'Un numéro finissant par 00 simule un refus.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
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
                onPressed: _loading ? null : _payer,
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_especes
                        ? 'Confirmer'
                        : 'Payer ${widget.commande.montantTotal.toStringAsFixed(0)} F'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}