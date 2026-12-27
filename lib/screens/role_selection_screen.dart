import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../theme/sats_theme.dart';
import '../widgets/sats_header.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  SatsRole? _selectedRole;

  @override
  void initState() {
    super.initState();
    _selectedRole = context.read<SatsAuthProvider>().currentUser?.role;
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<SatsAuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SatsWelcomeBanner(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SatsPillHeading(text: 'SELECT YOUR ROLE'),
                    const SizedBox(height: 16),
                    const Text(
                      'Please choose your assigned\nsession role to continue',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: SatsColors.dark,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ...SatsRole.values.map((role) {
                      final isSelected = _selectedRole == role;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: SizedBox(
                          height: 46,
                          child: ElevatedButton.icon(
                            onPressed: () => setState(() => _selectedRole = role),
                            icon: Icon(role.icon, size: 20),
                            label: Text(role.label),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isSelected
                                  ? SatsColors.dark
                                  : SatsColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: isSelected
                                    ? const BorderSide(
                                        color: SatsColors.highlight,
                                        width: 2,
                                      )
                                    : BorderSide.none,
                              ),
                              textStyle: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 46,
                      child: FilledButton.icon(
                        onPressed: auth.isLoading || _selectedRole == null
                            ? null
                            : () => auth.confirmRole(_selectedRole!),
                        icon: const Icon(Icons.verified, size: 18),
                        label: auth.isLoading
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text('CONFIRM ROLE'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: auth.isLoading ? null : auth.signOut,
                      child: const Text(
                        'Sign Out',
                        style: TextStyle(color: SatsColors.mutedText, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}