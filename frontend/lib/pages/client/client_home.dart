import 'package:flutter/material.dart';
import 'accueil_page.dart';
import 'commandes_page.dart';
import 'favoris_page.dart';
import 'profil_page.dart';

class ClientHome extends StatefulWidget {
  const ClientHome({super.key});
  @override
  State<ClientHome> createState() => _ClientHomeState();
}

class _ClientHomeState extends State<ClientHome> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // L'accueil reste en mémoire ; les autres onglets se rechargent à chaque visite
      body: IndexedStack(
        index: _index,
        children: [
          const AccueilPage(),
          _index == 1 ? const FavorisPage() : const SizedBox.shrink(),
          _index == 2 ? const CommandesPage() : const SizedBox.shrink(),
          _index == 3 ? const ProfilPage() : const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.local_gas_station_outlined),
              selectedIcon: Icon(Icons.local_gas_station),
              label: 'Stations'),
          NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite),
              label: 'Favoris'),
          NavigationDestination(
              icon: Icon(Icons.shopping_bag_outlined),
              selectedIcon: Icon(Icons.shopping_bag),
              label: 'Commandes'),
          NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profil'),
        ],
      ),
    );
  }
}