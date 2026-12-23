import 'package:flutter/material.dart';

import '../../services/auth_service.dart';

String _libelleRole(String? role) {
  switch (role) {
    case 'gerant':
      return 'Gérant';
    case 'admin':
      return 'Administrateur';
    default:
      return 'Client';
  }
}

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});
  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final _infoKey = GlobalKey<FormState>();
  final _mdpKey = GlobalKey<FormState>();

  late final _nom = TextEditingController(
    text: AuthService.instance.user.value?.nom,
  );
  late final _prenom = TextEditingController(
    text: AuthService.instance.user.value?.prenom,
  );
  late final _email = TextEditingController(
    text: AuthService.instance.user.value?.email,
  );

  final _actuel = TextEditingController();
  final _nouveau = TextEditingController();
  final _confirm = TextEditingController();

  bool _savingInfo = false;
  bool _savingMdp = false;

  @override
  void dispose() {
    for (final c in [_nom, _prenom, _email, _actuel, _nouveau, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  Future<void> _enregistrerInfos() async {
    if (!_infoKey.currentState!.validate()) return;
    setState(() => _savingInfo = true);
    final erreur = await AuthService.instance.updateProfil(
      nom: _nom.text.trim(),
      prenom: _prenom.text.trim(),
      email: _email.text.trim(),
    );
    if (!mounted) return;
    setState(() => _savingInfo = false);
    _message(erreur ?? 'Profil mis à jour');
  }

  Future<void> _changerMotDePasse() async {
    if (!_mdpKey.currentState!.validate()) return;
    setState(() => _savingMdp = true);
    final erreur = await AuthService.instance.changerMotDePasse(
      actuel: _actuel.text,
      nouveau: _nouveau.text,
      confirmation: _confirm.text,
    );
    if (!mounted) return;
    setState(() => _savingMdp = false);
    if (erreur == null) {
      _actuel.clear();
      _nouveau.clear();
      _confirm.clear();
    }
    _message(erreur ?? 'Mot de passe modifié');
  }

  Widget _champ(
    TextEditingController c,
    String label, {
    TextInputType? type,
    bool secret = false,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        keyboardType: type,
        obscureText: secret,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.user.value;
    final initiales = user == null
        ? '?'
        : '${user.prenom.isNotEmpty ? user.prenom[0] : ''}${user.nom.isNotEmpty ? user.nom[0] : ''}'
              .toUpperCase();

    String? requis(String? v) =>
        (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(radius: 36, child: Text(initiales)),
                const SizedBox(height: 8),
                Text(
                  user?.nomComplet ?? '',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Chip(label: Text(_libelleRole(user?.role))),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Mes informations',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Form(
            key: _infoKey,
            child: Column(
              children: [
                _champ(_nom, 'Nom', validator: requis),
                _champ(_prenom, 'Prénom', validator: requis),
                _champ(
                  _email,
                  'Email',
                  type: TextInputType.emailAddress,
                  validator: (v) =>
                      (v == null || !v.contains('@')) ? 'Email invalide' : null,
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _savingInfo ? null : _enregistrerInfos,
                    child: _savingInfo
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Enregistrer'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Text(
            'Changer mon mot de passe',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Form(
            key: _mdpKey,
            child: Column(
              children: [
                _champ(
                  _actuel,
                  'Mot de passe actuel',
                  secret: true,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Champ obligatoire' : null,
                ),
                _champ(
                  _nouveau,
                  'Nouveau mot de passe',
                  secret: true,
                  validator: (v) => (v == null || v.length < 6)
                      ? '6 caractères minimum'
                      : null,
                ),
                _champ(
                  _confirm,
                  'Confirmer le nouveau mot de passe',
                  secret: true,
                  validator: (v) => v != _nouveau.text
                      ? 'Les mots de passe ne correspondent pas'
                      : null,
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonal(
                    onPressed: _savingMdp ? null : _changerMotDePasse,
                    child: _savingMdp
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Modifier le mot de passe'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          OutlinedButton.icon(
            icon: const Icon(Icons.logout),
            label: const Text('Se déconnecter'),
            onPressed: () {
              Navigator.of(context).popUntil((r) => r.isFirst);
              AuthService.instance.logout();
            },
          ),
        ],
      ),
    );
  }
}
