import 'package:flutter/material.dart';
import '../theme/sats_theme.dart';

class SatsWelcomeBanner extends StatelessWidget {
  const SatsWelcomeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: SatsColors.primary,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                '9:41',
                style: TextStyle(
                  color: SatsColors.dark,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'SATS / JPK SAKURA',
                style: TextStyle(
                  color: SatsColors.dark,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'WELCOME TO SAKURA ADMIN\nAND TREASURY SYSTEM',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: SatsColors.dark,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class SatsPillHeading extends StatelessWidget {
  final String text;
  const SatsPillHeading({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: SatsColors.softCyanPill,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: SatsColors.dark,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class SatsRoleTopBar extends StatelessWidget {
  final VoidCallback onBackToRoleSelection;

  const SatsRoleTopBar({super.key, required this.onBackToRoleSelection});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: SatsColors.cardWhite,
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                '9:41',
                style: TextStyle(
                  color: SatsColors.dark,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'SATS / JPK SAKURA',
                style: TextStyle(
                  color: SatsColors.dark,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: onBackToRoleSelection,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: Row(
                    children: const [
                      Icon(Icons.arrow_back, color: SatsColors.dark, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Role Selection',
                        style: TextStyle(
                          color: SatsColors.dark,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                decoration: BoxDecoration(
                  color: SatsColors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'SATS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}