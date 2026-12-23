import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/auth_header.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _prenom = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String _role = 'client';
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_nom, _prenom, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final erreur = await AuthService.instance.register(
      nom: _nom.text.trim(),
      prenom: _prenom.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
      role: _role,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (erreur != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(erreur)));
    } else {
      // On revient à la racine : AuthGate affiche le bon espace
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  Widget _champ(TextEditingController c, String label, IconData icone,
      {TextInputType? type,
      bool secret = false,
      String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        keyboardType: type,
        obscureText: secret,
        decoration: AppTheme.champ(label, icone: icone),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String? requis(String? v) =>
        (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            const AuthHeader(
              titre: 'Créer un compte',
              sousTitre: 'Rejoins Energis en quelques secondes',
              retour: true,
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                              value: 'client',
                              label: Text('Client'),
                              icon: Icon(Icons.person)),
                          ButtonSegment(
                              value: 'gerant',
                              label: Text('Gérant'),
                              icon: Icon(Icons.store)),
                        ],
                        selected: {_role},
                        onSelectionChanged: (s) =>
                            setState(() => _role = s.first),
                      ),
                    ),
                    if (_role == 'gerant')
                      const Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: Text(
                          'Un compte gérant doit être validé par un administrateur avant utilisation.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    const SizedBox(height: 24),
                    _champ(_nom, 'Nom', Icons.person_outline,
                        validator: requis),
                    _champ(_prenom, 'Prénom', Icons.badge_outlined,
                        validator: requis),
                    _champ(_email, 'Email', Icons.mail_outline,
                        type: TextInputType.emailAddress,
                        validator: (v) => (v == null || !v.contains('@'))
                            ? 'Email invalide'
                            : null),
                    _champ(_password, 'Mot de passe', Icons.lock_outline,
                        secret: true,
                        validator: (v) => (v == null || v.length < 6)
                            ? '6 caractères minimum'
                            : null),
                    _champ(_confirm, 'Confirmer le mot de passe',
                        Icons.lock_outline,
                        secret: true,
                        validator: (v) => v != _password.text
                            ? 'Les mots de passe ne correspondent pas'
                            : null),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Text("S'inscrire"),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}