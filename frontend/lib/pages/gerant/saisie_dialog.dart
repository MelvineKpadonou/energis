import 'package:flutter/material.dart';

/// Description d'un champ de la boîte de dialogue
class Champ {
  final String label;
  final String valeur;
  final bool nombre;

  Champ(this.label, this.valeur, {this.nombre = false});
}

/// Accepte "650" ou "650,5"
double? lireNombre(String texte) =>
    double.tryParse(texte.trim().replaceAll(',', '.'));

/// Ouvre une fenêtre et renvoie ce qui a été tapé (null si on annule)
Future<List<String>?> demanderSaisie(
  BuildContext context, {
  required String titre,
  required List<Champ> champs,
}) {
  return showDialog<List<String>>(
    context: context,
    builder: (_) => _SaisieDialog(titre: titre, champs: champs),
  );
}

class _SaisieDialog extends StatefulWidget {
  final String titre;
  final List<Champ> champs;

  const _SaisieDialog({required this.titre, required this.champs});

  @override
  State<_SaisieDialog> createState() => _SaisieDialogState();
}

class _SaisieDialogState extends State<_SaisieDialog> {
  final _formKey = GlobalKey<FormState>();
  late final List<TextEditingController> _controllers = [
    for (final c in widget.champs) TextEditingController(text: c.valeur)
  ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  String? _controler(String? v, Champ champ) {
    if (v == null || v.trim().isEmpty) return 'Champ obligatoire';
    if (champ.nombre) {
      final n = lireNombre(v);
      if (n == null || n < 0) return 'Nombre invalide';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.titre),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.champs.length; i++)
              TextFormField(
                controller: _controllers[i],
                keyboardType: widget.champs[i].nombre
                    ? const TextInputType.numberWithOptions(decimal: true)
                    : TextInputType.text,
                decoration:
                    InputDecoration(labelText: widget.champs[i].label),
                validator: (v) => _controler(v, widget.champs[i]),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
                context, [for (final c in _controllers) c.text.trim()]);
          },
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
