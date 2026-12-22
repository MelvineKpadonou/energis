import 'package:flutter/material.dart';
import '../../models/avis.dart';
import '../../services/avis_service.dart';

String _date(DateTime? d) {
  if (d == null) return '';
  String deux(int n) => n.toString().padLeft(2, '0');
  return '${deux(d.day)}/${deux(d.month)}/${d.year}';
}

Widget _etoiles(int note, {double taille = 16}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
        (i) => Icon(i < note ? Icons.star : Icons.star_border,
            size: taille, color: Colors.amber),
      ),
    );

class AvisSection extends StatefulWidget {
  final int stationId;
  final VoidCallback onChange;
  const AvisSection({super.key, required this.stationId, required this.onChange});

  @override
  State<AvisSection> createState() => _AvisSectionState();
}

class _AvisSectionState extends State<AvisSection> {
  AvisResume? _resume;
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
      final r = await AvisService.liste(widget.stationId);
      if (!mounted) return;
      setState(() {
        _resume = r;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _erreur = 'Impossible de charger les avis';
        _loading = false;
      });
    }
  }

  Future<void> _donnerAvis() async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AvisSheet(
        stationId: widget.stationId,
        existant: _resume?.monAvis,
      ),
    );
    if (ok == true) {
      await _charger();
      widget.onChange();
    }
  }

  Future<void> _supprimer() async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ton avis ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirme != true) return;

    final erreur = await AvisService.supprimer(widget.stationId);
    if (!mounted) return;
    if (erreur != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(erreur)));
      return;
    }
    await _charger();
    widget.onChange();
  }

  @override
  Widget build(BuildContext context) {
    final titre = Theme.of(context)
        .textTheme
        .titleMedium
        ?.copyWith(fontWeight: FontWeight.bold);

    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_erreur != null) {
      return Column(
        children: [
          Text(_erreur!),
          TextButton(onPressed: _charger, child: const Text('Réessayer')),
        ],
      );
    }

    final r = _resume!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Avis', style: titre),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.star, color: Colors.amber),
            const SizedBox(width: 6),
            Text(r.moyenne != null
                ? '${r.moyenne!.toStringAsFixed(1)} / 5 · ${r.total} avis'
                : 'Aucun avis pour l\'instant'),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            FilledButton.tonalIcon(
              icon: const Icon(Icons.rate_review_outlined),
              label: Text(
                  r.monAvis == null ? 'Donner mon avis' : 'Modifier mon avis'),
              onPressed: _donnerAvis,
            ),
            if (r.monAvis != null)
              TextButton(onPressed: _supprimer, child: const Text('Supprimer')),
          ],
        ),
        const SizedBox(height: 8),
        for (final a in r.avis)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(a.auteur,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      Text(_date(a.date),
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 4),
                  _etoiles(a.note),
                  if (a.commentaire != null && a.commentaire!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(a.commentaire!),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _AvisSheet extends StatefulWidget {
  final int stationId;
  final Avis? existant;
  const _AvisSheet({required this.stationId, this.existant});

  @override
  State<_AvisSheet> createState() => _AvisSheetState();
}

class _AvisSheetState extends State<_AvisSheet> {
  late int _note = widget.existant?.note ?? 0;
  late final _commentaire =
      TextEditingController(text: widget.existant?.commentaire ?? '');
  bool _loading = false;
  String? _erreur;

  @override
  void dispose() {
    _commentaire.dispose();
    super.dispose();
  }

  Future<void> _envoyer() async {
    if (_note == 0) {
      setState(() => _erreur = 'Choisis une note de 1 à 5');
      return;
    }
    setState(() {
      _loading = true;
      _erreur = null;
    });
    final erreur = await AvisService.envoyer(
        widget.stationId, _note, _commentaire.text.trim());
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
            Text(
              widget.existant == null ? 'Donner mon avis' : 'Modifier mon avis',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (i) => IconButton(
                  iconSize: 36,
                  color: Colors.amber,
                  icon: Icon(i < _note ? Icons.star : Icons.star_border),
                  onPressed: () => setState(() => _note = i + 1),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _commentaire,
              maxLines: 3,
              maxLength: 500,
              decoration: const InputDecoration(
                  labelText: 'Commentaire (facultatif)',
                  border: OutlineInputBorder()),
            ),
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
                    : const Text('Publier'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}