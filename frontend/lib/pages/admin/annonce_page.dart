import 'package:flutter/material.dart';

import '../../services/admin_service.dart';

class AnnoncePage extends StatefulWidget {
  const AnnoncePage({super.key});

  @override
  State<AnnoncePage> createState() => _AnnoncePageState();
}

class _AnnoncePageState extends State<AnnoncePage>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _titreController;
  late final TextEditingController _messageController;
  String? _zoneSelectionnee;
  String? _cibleSelectionnee;
  bool _loading = true;
  bool _envoi = false;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _titreController = TextEditingController();
    _messageController = TextEditingController();
    _cibleSelectionnee = 'tous';
    _loading = false;
  }

  @override
  void dispose() {
    _titreController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Envoyer une annonce'),
        automaticallyImplyLeading: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _erreur != null
              ? Center(child: Text(_erreur!))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _champTexteTitre(),
                      const SizedBox(height: 16),
                      _champTexteMessage(),
                      const SizedBox(height: 16),
                      _choixCible(),
                      const SizedBox(height: 16),
                      _choixZone(),
                      const SizedBox(height: 24),
                      _boutonEnvoyer(),
                    ],
                  ),
                ),
    );
  }

  Widget _champTexteTitre() {
    return TextField(
      controller: _titreController,
      decoration: InputDecoration(
        labelText: 'Titre',
        hintText: 'Entrez un titre pour l\'annonce',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        filled: true,
        fillColor: Colors.white,
        prefixIcon: const Icon(Icons.subject),
      ),
      maxLines: 1,
    );
  }

  Widget _champTexteMessage() {
    return TextField(
      controller: _messageController,
      decoration: InputDecoration(
        labelText: 'Message',
        hintText: 'Entrez le message de l\'annonce',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        filled: true,
        fillColor: Colors.white,
        prefixIcon: const Icon(Icons.message),
        isDense: true,
      ),
      maxLines: 3,
    );
  }

  Widget _choixCible() {
    return DropdownButtonFormField<String>(
      value: _cibleSelectionnee,
      decoration: InputDecoration(
        labelText: 'Cible',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      items: const [
        DropdownMenuItem(value: 'tous', child: Text('Tous les utilisateurs')),
        DropdownMenuItem(value: 'gerants', child: Text('Géranats uniquement')),
        DropdownMenuItem(value: 'clients', child: Text('Clients uniquement')),
      ],
      onChanged: (value) {
        setState(() => _cibleSelectionnee = value);
      },
    );
  }

  Widget _choixZone() {
    return DropdownButtonFormField<String>(
      value: _zoneSelectionnee,
      decoration: InputDecoration(
        labelText: 'Zone',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      items: const [
        DropdownMenuItem(value: null, child: Text('Toutes les zones')),
        DropdownMenuItem(value: 'zone_1', child: Text('Zone 1')),
        DropdownMenuItem(value: 'zone_2', child: Text('Zone 2')),
        DropdownMenuItem(value: 'zone_3', child: Text('Zone 3')),
      ],
      onChanged: (value) {
        setState(() => _zoneSelectionnee = value);
      },
    );
  }

  Widget _boutonEnvoyer() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _envoi ? null : _envoyerAnnonce,
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: Theme.of(context).colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _envoi
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor:
                      AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Text(
                'Envoyer l\'annonce',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
      ),
    );
  }

  Future<void> _envoyerAnnonce() async {
    setState(() => _envoi = true);
    _erreur = null;
    try {
      final result = await AdminService.envoyerAnnonce(
        _titreController.text,
        _messageController.text,
        zone: _zoneSelectionnee,
        cible: _cibleSelectionnee!,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Annonce envoyée avec succès')),
      );
      _titreController.clear();
      _messageController.clear();
      setState(() => _envoi = false);
    } catch (e) {
      setState(() {
        _erreur = e.toString();
      });
      setState(() => _envoi = false);
    }
  }
}