import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/auth_gate.dart';
import 'theme/sats_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const SatsApp());
}

class SatsApp extends StatelessWidget {
  const SatsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SatsAuthProvider(),
      child: MaterialApp(
        title: 'SATS',
        debugShowCheckedModeBanner: false,
        theme: buildSatsTheme(),
        home: const AuthGate(),
      ),
    );
  }
}
