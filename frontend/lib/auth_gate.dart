import 'package:flutter/material.dart';

import 'models/app_user.dart';
import 'services/auth_service.dart';
import 'pages/auth/login_page.dart';
import 'pages/client/client_home.dart';
import 'pages/gerant/gerant_home.dart';
import 'pages/placeholder_page.dart' hide GerantHome, AdminHome;
import 'pages/admin/admin_home.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppUser?>(
      valueListenable: AuthService.instance.user,
      builder: (context, user, _) {
        if (user == null) return const LoginPage();
        switch (user.role) {
          case 'admin':
            return const AdminHome();
          case 'gerant':
            return user.valide ? const GerantHome() : const AttentePage();
          default:
            return const ClientHome();
        }
      },
    );
  }
}
