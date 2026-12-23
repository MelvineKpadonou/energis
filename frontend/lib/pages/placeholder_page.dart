import 'package:flutter/material.dart';

class PlaceholderPage extends StatelessWidget {
  final String titre;
  const PlaceholderPage({super.key, required this.titre});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titre),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Se d\'enregistrer',
            onPressed: null,
          ),
        ],
      ),
      body: Center(child: Text('Bonjour')),
    );
  }
}

class GerantHome extends PlaceholderPage {
  const GerantHome({super.key}) : super(titre: 'Espace gérant');
}

class AdminHome extends PlaceholderPage {
  const AdminHome({super.key}) : super(titre: 'Espace administrateur');
}

class AttentePage extends PlaceholderPage {
  const AttentePage({super.key}) : super(titre: 'Compte en attente de validation');
}