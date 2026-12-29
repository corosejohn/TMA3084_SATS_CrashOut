//LydiaAnakPegabang104812
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_user.dart';
import '../providers/auth_provider.dart';
import '../theme/sats_theme.dart';
import '../widgets/sats_header.dart';
import 'ai_pre_verification_screen.dart';

// Annie's modules (FR-06, FR-07, FR-08)
import '../features/deadlines/deadlines_list_screen.dart';
import '../features/deadlines/set_deadline_screen.dart';
import '../features/treasury/treasury_repository_screen.dart';
import '../features/booking/appointment_booking_screen.dart';

// Corina's modules (FR-02, FR-04, FR-09)
import '../features/templates/template_library_screen.dart';
import '../features/status/status_dashboard_screen.dart';
import '../features/signoff/preprint_signoff_screen.dart';

// Farid's modules (FR-03, FR-05)
import 'm3_0_template_library.dart';
import 'm3_1_submit_document.dart';
import 'm3_3_fifo_review_queue.dart';
import 'm5_1_memo_approval.dart';
import 'm5_2_admin_audit_override.dart';

class RoleHomeScreen extends StatelessWidget {
  final AppUser user;

  const RoleHomeScreen({super.key, required this.user});

  void _open(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _openAiCheck(BuildContext context) {
    _open(context, const AiPreVerificationScreen());
  }

  void _openM30(BuildContext context) {
    _open(
      context,
      M30TemplateLibraryScreen(
        onUseTemplate: (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Template selected')),
          );
        },
        onUploadDraft: (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Upload draft triggered')),
          );
        },
      ),
    );
  }

  void _openM31(BuildContext context) {
    _open(
      context,
      M31SubmitDocumentScreen(
        onSaveDraft: (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Draft saved')),
          );
        },
        onSubmit: (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Document submitted')),
          );
        },
        onValidationBlocked: (reasons) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Blocked: ${reasons.join(', ')}')),
          );
        },
      ),
    );
  }

  void _openM33(BuildContext context) {
    _open(
      context,
      M33FifoReviewQueueScreen(
        submissions: const <QueueSubmission>[],
        onSelectSubmission: (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Selected submission')),
          );
        },
      ),
    );
  }

  void _openM51(BuildContext context) {
    _open(
      context,
      M51MemoApprovalScreen(
        memoTitle: 'Memo: Sakura Sports Carnival Venue Booking',
        lastIssuedNumber: 'SATS/2026/001',
        newNoJilid: 'SATS/2026/002',
        isIssued: false,
        onApproveAndGenerate: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Memo approved & generated')),
          );
        },
        onOpenAdminOverride: () => _openM52(context),
      ),
    );
  }

  void _openM52(BuildContext context) {
    _open(
      context,
      M52AdminAuditOverrideScreen(
        initialMemoNumber: 'SATS/2026/002',
        auditTrail: const <AuditTrailItem>[],
        onConfirmOverride: (memoNo, reason, actor) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Override confirmed: $memoNo')),
          );
        },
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
                    const SizedBox(height: 18),
                    const Text(
                      'All SATS Modules',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: SatsColors.dark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildQuickAccessGrid(context),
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
                  _NavItem(
                    icon: Icons.home_outlined,
                    label: 'Home',
                    active: true,
                    onTap: () {},
                  ),
                  _NavItem(
                    icon: Icons.description_outlined,
                    label: 'Templates',
                    onTap: () => _open(context, const TemplateLibraryScreen()),
                  ),
                  _NavItem(
                    icon: Icons.dashboard_outlined,
                    label: 'Status',
                    onTap: () => _open(context, const StatusDashboardScreen()),
                  ),
                  _NavItem(
                    icon: Icons.event_outlined,
                    label: 'Deadlines',
                    onTap: () => _open(context, const DeadlinesListScreen()),
                  ),
                  _NavItem(
                    icon: Icons.auto_awesome_outlined,
                    label: 'AI Check',
                    onTap: () => _openAiCheck(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAccessGrid(BuildContext context) {
    final items = <_ModuleTileData>[
      _ModuleTileData(
        'Templates (FR-02)',
        Icons.folder_copy_outlined,
        () => _open(context, const TemplateLibraryScreen()),
      ),
      _ModuleTileData(
        'Status (FR-04)',
        Icons.track_changes_outlined,
        () => _open(context, const StatusDashboardScreen()),
      ),
      _ModuleTileData(
        'Sign-off (FR-09)',
        Icons.verified_outlined,
        () => _open(context, const PreprintSignoffScreen()),
      ),
      _ModuleTileData(
        'Deadlines (FR-06)',
        Icons.calendar_month_outlined,
        () => _open(context, const DeadlinesListScreen()),
      ),
      _ModuleTileData(
        'Set Deadline',
        Icons.edit_calendar_outlined,
        () => _open(context, const SetDeadlineScreen()),
      ),
      _ModuleTileData(
        'Treasury (FR-07)',
        Icons.account_balance_wallet_outlined,
        () => _open(context, const TreasuryRepositoryScreen()),
      ),
      _ModuleTileData(
        'Booking (FR-08)',
        Icons.schedule_outlined,
        () => _open(context, const AppointmentBookingScreen()),
      ),
      _ModuleTileData(
        'Submit Doc (FR-03)',
        Icons.upload_file_outlined,
        () => _openM31(context),
      ),
      _ModuleTileData(
        'Review Queue (FR-03)',
        Icons.queue_outlined,
        () => _openM33(context),
      ),
      _ModuleTileData(
        'M3 Templates',
        Icons.library_books_outlined,
        () => _openM30(context),
      ),
      _ModuleTileData(
        'Memo Approval (FR-05)',
        Icons.approval_outlined,
        () => _openM51(context),
      ),
      _ModuleTileData(
        'Admin Audit (FR-05)',
        Icons.admin_panel_settings_outlined,
        () => _openM52(context),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.8,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        return InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: SatsColors.cardWhite,
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x143E2F59),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(item.icon, size: 18, color: SatsColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: SatsColors.dark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
          InkWell(
            onTap: () => _open(context, const PreprintSignoffScreen()),
            borderRadius: BorderRadius.circular(10),
            child: const _DashboardCard(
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
                    'Open Pre-print Sign-off →',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: () => _openM51(context),
            borderRadius: BorderRadius.circular(10),
            child: const _DashboardCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Memo: Sakura Sports Carnival Venue Booking',
                          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Ready to Sign-off',
                          style: TextStyle(fontSize: 11, color: SatsColors.mutedText),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  _StatusBadge('VERIFIED', SatsColors.softCyanPill, SatsColors.dark),
                ],
              ),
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
          InkWell(
            onTap: () => _openM33(context),
            borderRadius: BorderRadius.circular(10),
            child: const _DashboardCard(
              child: Text(
                'Review & Check Kertas Kerja (Open FIFO Queue →)',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: () => _open(context, const StatusDashboardScreen()),
            borderRadius: BorderRadius.circular(10),
            child: const _DashboardCard(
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
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: () => _open(context, const DeadlinesListScreen()),
            borderRadius: BorderRadius.circular(10),
            child: const _DashboardCard(
              child: ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.fact_check_outlined, color: SatsColors.dark),
                title: Text(
                  'Deadlines & Revisions',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                ),
                subtitle: Text('12 December 2026', style: TextStyle(fontSize: 11)),
              ),
            ),
          ),
        ];

      case SatsRole.treasurer:
        return [
          InkWell(
            onTap: () => _open(context, const DeadlinesListScreen()),
            borderRadius: BorderRadius.circular(10),
            child: const _DashboardCard(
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
            onPressed: () => _open(context, const TreasuryRepositoryScreen()),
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
          InkWell(
            onTap: () => _open(context, const StatusDashboardScreen()),
            borderRadius: BorderRadius.circular(10),
            child: const _DashboardCard(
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
                  onPressed: () => _openM31(context),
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

class _ModuleTileData {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  const _ModuleTileData(this.title, this.icon, this.onTap);
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 3,
              margin: const EdgeInsets.only(bottom: 5),
              color: active ? SatsColors.primary : Colors.transparent,
            ),
            Icon(icon, size: 21, color: active ? SatsColors.primary : SatsColors.dark),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: active ? SatsColors.primary : SatsColors.dark,
              ),
            ),
          ],
        ),
      ),
    );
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