import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/sats_theme.dart';
import 'login_screen.dart';
import 'role_home_screen.dart';
import 'role_selection_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SatsAuthProvider>(
      builder: (context, auth, _) {
        if (!auth.isAuthenticated) {
          return const LoginScreen();
        }

        final user = auth.currentUser;
        if (user == null) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: SatsColors.primary),
            ),
          );
        }

        if (user.role == null || auth.forceRoleSelection) {
          return const RoleSelectionScreen();
        }

        return RoleHomeScreen(user: user);
      },
    );
  }
}