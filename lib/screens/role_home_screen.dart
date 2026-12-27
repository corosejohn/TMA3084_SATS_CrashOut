//LydiaAnakPegabang104812
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../theme/sats_theme.dart';
import '../widgets/sats_header.dart';
import 'ai_pre_verification_screen.dart';

class RoleHomeScreen extends StatelessWidget {
  final AppUser user;

  const RoleHomeScreen({super.key, required this.user});

  void _openAiCheck(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AiPreVerificationScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = user.role ?? SatsRole.jpkCommittee;
    final auth = context.read<SatsAuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SatsRoleTopBar(onBackToRoleSelection: auth.openRoleSelection),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: SatsColors.primary,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            role == SatsRole.treasurer ? 'TREASURY' : role.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'role') auth.openRoleSelection();
                            if (value == 'logout') auth.signOut();
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'role', child: Text('Switch Role')),
                            PopupMenuItem(value: 'logout', child: Text('Sign Out')),
                          ],
                          child: const CircleAvatar(
                            radius: 16,
                            backgroundColor: SatsColors.dark,
                            child: Icon(Icons.person, color: Colors.white, size: 18),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      role == SatsRole.treasurer
                          ? 'WELCOME, TREASURER'
                          : 'WELCOME, ${role.label}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: SatsColors.dark,
                      ),
                    ),
                    Text(
                      role.subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: SatsColors.dark,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ..._buildRoleBody(context, role),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: SatsColors.cardWhite,
                border: Border(top: BorderSide(color: Color(0xFFECEAEF))),
              ),
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 44,
                        height: 3,
                        margin: const EdgeInsets.only(bottom: 6),
                        color: SatsColors.primary,
                      ),
                      const Icon(Icons.home_outlined, size: 22, color: SatsColors.dark),
                      const Text(
                        'Home',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: SatsColors.dark,
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () => _openAiCheck(context),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(height: 9),
                          Icon(Icons.auto_awesome_outlined, size: 22, color: SatsColors.dark),
                          Text(
                            'AI Check',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: SatsColors.dark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildRoleBody(BuildContext context, SatsRole role) {
    switch (role) {
      case SatsRole.president:
        return [
          Row(
            children: const [
              Expanded(
                child: _DashboardCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pending Sign-off', style: TextStyle(fontSize: 11)),
                      SizedBox(height: 4),
                      Text(
                        '3 Papers',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Verified by Secretary & Treasurer',
                        style: TextStyle(fontSize: 10, color: SatsColors.mutedText),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _DashboardCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Signed This Week', style: TextStyle(fontSize: 11)),
                      SizedBox(height: 4),
                      Text(
                        '8 Docs',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Ready to Print',
                        style: TextStyle(fontSize: 10, color: SatsColors.mutedText),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _DashboardCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kertas Kerja: Sakura Showcase 2026',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                Text(
                  'Submitted by: PD Sakura Showcase 2026',
                  style: TextStyle(fontSize: 11, color: SatsColors.mutedText),
                ),
                SizedBox(height: 6),
                _StatusBadge('PRE-APPROVE FOR PRINTING', SatsColors.primary, Colors.white),
                SizedBox(height: 6),
                Text(
                  'View Full Detail',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const _DashboardCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Memo: Sakura Sports Carnival Venue Booking',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                    ),
                    Text(
                      'Ready to Sign-off',
                      style: TextStyle(fontSize: 11, color: SatsColors.mutedText),
                    ),
                  ],
                ),
                _StatusBadge('VERIFIED', SatsColors.softCyanPill, SatsColors.dark),
              ],
            ),
          ),
        ];

      case SatsRole.secretary:
        return [
          FilledButton.icon(
            onPressed: () => _openAiCheck(context),
            icon: const Icon(Icons.auto_awesome, size: 16),
            label: const Text('Run AI Check on Drafts'),
          ),
          const SizedBox(height: 10),
          const _DashboardCard(
            child: Text(
              'Review & Check Kertas Kerja',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
            ),
          ),
          const SizedBox(height: 10),
          const _DashboardCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kertas Kerja Sakura Showcase 2026',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                Text(
                  'Oldest - 12 December 2026, 10:00 AM',
                  style: TextStyle(fontSize: 11, color: SatsColors.mutedText),
                ),
                SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Lydia (Program Director)',
                      style: TextStyle(fontSize: 11, color: SatsColors.mutedText),
                    ),
                    _StatusBadge(
                      'UNDER REVIEW',
                      SatsColors.softCyanPill,
                      SatsColors.dark,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const _DashboardCard(
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.fact_check_outlined, color: SatsColors.dark),
              title: Text(
                'Request Revision',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
              ),
              subtitle: Text('12 December 2026', style: TextStyle(fontSize: 11)),
            ),
          ),
        ];

      case SatsRole.treasurer:
        return [
          const _DashboardCard(
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.warning_amber_rounded, color: SatsColors.dark),
              title: Text(
                'Upcoming Deadline: Sakura Showcase 2026',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
              ),
              subtitle: Text('Due Today: 5:00 PM', style: TextStyle(fontSize: 11)),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () => _openAiCheck(context),
            icon: const Icon(Icons.auto_awesome, size: 16),
            label: const Text('Run AI Budget Pre-Check'),
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Review Budget',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              Text(
                '2 Pending',
                style: TextStyle(fontSize: 11, color: SatsColors.mutedText),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const _DashboardCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Sakura Showcase 2026',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    Text(
                      'RM 3,450.00',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ],
                ),
                Text(
                  'Lydia (Program Director)',
                  style: TextStyle(fontSize: 11, color: SatsColors.mutedText),
                ),
                Text(
                  '12 December 2026, 10:00 AM',
                  style: TextStyle(fontSize: 11, color: SatsColors.mutedText),
                ),
                SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _StatusBadge(
                        'REJECTED',
                        SatsColors.softCyanPill,
                        SatsColors.dark,
                      ),
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: _StatusBadge(
                        'REVISION',
                        SatsColors.softCyanPill,
                        SatsColors.dark,
                      ),
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: _StatusBadge(
                        'APPROVED',
                        SatsColors.softCyanPill,
                        SatsColors.dark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.cloud_upload_outlined, size: 18),
            label: const Text('Upload Receipts & Reports'),
          ),
        ];

      case SatsRole.jpkCommittee:
        return [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: const [
              _StatusBadge('DRAFT', Color(0xFFFDE68A), SatsColors.dark),
              _StatusBadge('SUBMITTED', Color(0xFFBBF7D0), SatsColors.dark),
              _StatusBadge('UNDER REV', Color(0xFFFEF08A), SatsColors.dark),
              _StatusBadge('APPROVED', Color(0xFF86EFAC), SatsColors.dark),
              _StatusBadge('REVISION REQ', Color(0xFFFECACA), SatsColors.dark),
              _StatusBadge('REJECTED', Color(0xFFFCA5A5), SatsColors.dark),
            ],
          ),
          const SizedBox(height: 12),
          const _DashboardCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kertas Kerja Sakura Showcase 2026',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                Text(
                  'Submitted - 12 December 2026, 10:00 AM',
                  style: TextStyle(fontSize: 11, color: SatsColors.mutedText),
                ),
                SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Lydia (Program Director)',
                      style: TextStyle(fontSize: 11, color: SatsColors.mutedText),
                    ),
                    _StatusBadge(
                      'UNDER REVIEW',
                      SatsColors.softCyanPill,
                      SatsColors.dark,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _DashboardCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'New Submission',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Ready to submit a finalized draft?',
                  style: TextStyle(fontSize: 11, color: SatsColors.mutedText),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.upload_file, size: 18),
                  label: const Text('Submit Document'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const _DashboardCard(
            child: Row(
              children: [
                Icon(Icons.lock_outline, size: 28, color: SatsColors.dark),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Treasury & Financial Records\nACCESS RESTRICTED - Authorized Treasurer & President Only',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                          color: SatsColors.dark,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Only Treasurer & President can get access to Treasury Records',
                        style: TextStyle(fontSize: 10, color: SatsColors.mutedText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ];
    }
  }
}

class _DashboardCard extends StatelessWidget {
  final Widget child;
  const _DashboardCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SatsColors.cardWhite,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x143E2F59),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;

  const _StatusBadge(this.text, this.bg, this.fg);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: fg,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}