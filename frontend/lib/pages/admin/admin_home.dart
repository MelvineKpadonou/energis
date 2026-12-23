import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import 'stats_zone_page.dart';
import 'historique_validation_page.dart';
import 'historique_suppression_page.dart';
import 'historique_blocage_page.dart';

import '../client/profil_page.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Espace administrateur'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Mon profil',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfilPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Se déconnecter',
            onPressed: AuthService.instance.logout,
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          StatistiqueZonePage(),
          HistoriqueValidationPage(),
          HistoriqueSuppressionPage(),
          HistoriqueBlocagePage(),

        ],
      ),
      bottomNavigationBar: _bottomNavigation(),
    );
  }

  Widget _bottomNavigation() {
    return Container(
      height: kBottomNavigationBarHeight,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        tabs: const [
          Tab(icon: Icon(Icons.bar_chart), ),
          Tab(icon: Icon(Icons.history), ),
          Tab(icon: Icon(Icons.delete), ),
          Tab(icon: Icon(Icons.lock), ),
          
        ],
        labelColor: Theme.of(context).colorScheme.primary,
        unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
        indicatorColor: Theme.of(context).colorScheme.primary,
        labelPadding: const EdgeInsets.symmetric(horizontal: 8),
        indicatorWeight: 3,
        dividerColor: Colors.transparent,
      ),
    );
  }
}
