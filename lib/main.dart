import 'package:flutter/material.dart';
import 'screens/m3_0_template_library.dart';
import 'screens/m3_1_submit_document.dart';
import 'screens/m3_2_validation_block.dart';
import 'screens/m3_3_fifo_review_queue.dart';
import 'screens/m3_4_review_detail.dart';
import 'screens/m3_5_decision_approved.dart';
import 'screens/m3_6_decision_rejected.dart';
import 'screens/m3_7_decision_revision.dart';
import 'screens/m3_8_applicant_feedback.dart';
import 'screens/m3_9_no_network.dart';
import 'screens/m5_1_memo_approval.dart';
import 'screens/m5_2_admin_audit_override.dart';

void main() => runApp(const SatsApp());

class SatsApp extends StatefulWidget {
  const SatsApp({super.key});

  @override
  State<SatsApp> createState() => _SatsAppState();
}

class _SatsAppState extends State<SatsApp> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();

  int _lastJilidNumber = 7;
  bool _jilidIssued = false;
  String _lastComment =
      'Please attach the signed program approval letter and correct the total in item 3.';

  final List<QueueSubmission> _queue = [
    QueueSubmission(
      title: 'Sakura Showcase 2026',
      type: 'Kertas Kerja',
      submittedTimeLabel: '10:00 AM',
      submittedAt: DateTime(2026, 12, 12, 10, 0),
      status: 'Submitted',
    ),
    QueueSubmission(
      title: 'Anggaran Majlis Makan Malam',
      type: 'Treasury Budget Form',
      submittedTimeLabel: '10:05 AM',
      submittedAt: DateTime(2026, 12, 12, 10, 5),
      status: 'Submitted',
    ),
    QueueSubmission(
      title: 'Memo Mesyuarat Agung',
      type: 'Official Memo',
      submittedTimeLabel: '10:10 AM',
      submittedAt: DateTime(2026, 12, 12, 10, 10),
      status: 'Submitted',
    ),
  ];

  final List<AuditTrailItem> _auditTrail = [
    const AuditTrailItem(
      summary: '008 voided by Admin, 13 Nov 09:12, reason: event cancelled before release',
    ),
    const AuditTrailItem(
      summary: '005 reassigned by Admin, 02 Nov 14:40, reason: duplicate entry',
    ),
  ];

  void _push(Widget page) {
    _navKey.currentState?.push(MaterialPageRoute(builder: (_) => page));
  }

  void _onNavTap(int index) {
    if (index == 1) {
      _navKey.currentState?.popUntil((route) => route.isFirst);
      return;
    }
    if (index == 3) {
      _push(_queueScreen());
      return;
    }
    if (index == 0) {
      _push(
        M38ApplicantFeedbackScreen(
          title: 'Sakura Showcase 2026',
          meta: 'Kertas Kerja · Program Director',
          reviewerComment: _lastComment,
          onEditAndResubmit: () => _push(_submitScreen()),
          onNavTap: _onNavTap,
        ),
      );
    }
  }

  Widget _templateScreen() {
    return M30TemplateLibraryScreen(
      onUseTemplate: (_) => _push(_submitScreen()),
      onUploadDraft: (_) => _push(_submitScreen()),
      navIndex: 1,
      onNavTap: _onNavTap,
    );
  }

  Widget _submitScreen() {
    return M31SubmitDocumentScreen(
      onSubmit: (payload) {
        setState(() {
          _queue.add(
            QueueSubmission(
              title: (payload['title'] ?? '').isEmpty
                  ? 'Untitled Submission'
                  : payload['title']!,
              type: payload['type'] ?? 'Kertas Kerja',
              submittedTimeLabel: 'Just now',
              submittedAt: DateTime.now(),
              status: 'Submitted',
            ),
          );
        });
        _push(_queueScreen());
      },
      onSaveDraft: (_) => _push(_queueScreen()),
      onValidationBlocked: (_) => _push(
        M32ValidationBlockScreen(
          initialTitle: 'Sakura Showcase 2026',
          initialAttachment: 'kertas_kerja_v3.docx',
          onRetrySubmit: (_) => _push(_queueScreen()),
          onSaveDraft: () => _push(_queueScreen()),
          onNavTap: _onNavTap,
        ),
      ),
      onNavTap: _onNavTap,
    );
  }

  Widget _queueScreen() {
    return M33FifoReviewQueueScreen(
      submissions: _queue,
      onSelectSubmission: (item) {
        _push(
          M34ReviewDetailScreen(
            title: item.title,
            meta: '${item.type} · 12 Dec 2026',
            attachment: 'kertas_kerja_v3.docx',
            budgetLabel: 'Budget RM 2,400.00',
            onApprove: (_) => _push(
              M35DecisionApprovedScreen(
                title: item.title,
                summary: '${item.type} · RM 2,400.00',
                reviewer: 'Secretary / Treasurer',
                decisionTime: '12 Dec 2026, 10:15 AM',
                onGenerateNoJilid: () => _push(_memoApprovalScreen(item.title)),
                onBackToQueue: () => _push(_queueScreen()),
                onNavTap: _onNavTap,
              ),
            ),
            onReject: (_) => _push(
              M36DecisionRejectedScreen(
                title: item.title,
                meta: '${item.type} · 12 Dec 2026',
                onConfirmReject: (_) => _push(_queueScreen()),
                onCancel: () => _navKey.currentState?.maybePop(),
                onNavTap: _onNavTap,
              ),
            ),
            onRevisionRequired: (comment) {
              if (comment.trim().isNotEmpty) _lastComment = comment.trim();
              _push(
                M37DecisionRevisionScreen(
                  title: item.title,
                  meta: '${item.type} · 12 Dec 2026',
                  onSendRevisionRequest: (c) {
                    _lastComment = c;
                    _push(
                      M38ApplicantFeedbackScreen(
                        title: item.title,
                        meta: '${item.type} · Program Director',
                        reviewerComment: _lastComment,
                        onEditAndResubmit: () => _push(_submitScreen()),
                        onNavTap: _onNavTap,
                      ),
                    );
                  },
                  onCancel: () => _navKey.currentState?.maybePop(),
                  onNavTap: _onNavTap,
                ),
              );
            },
            onPreviewConnectionLoss: (comment) => _push(
              M39NoNetworkScreen(
                title: item.title,
                initialComment: comment.isEmpty ? _lastComment : comment,
                onRevisionRequired: (c) {
                  _lastComment = c;
                  _push(_queueScreen());
                },
                onRetry: (_) => _push(_queueScreen()),
                onNavTap: _onNavTap,
              ),
            ),
            onNavTap: _onNavTap,
          ),
        );
      },
      onNavTap: _onNavTap,
    );
  }

 Widget _memoApprovalScreen(String title) {
  final lastStr = _lastJilidNumber.toString().padLeft(3, '0');
  final nextStr = (_lastJilidNumber + 1).toString().padLeft(3, '0');

  return StatefulBuilder(
    builder: (context, setLocal) => M51MemoApprovalScreen(
      memoTitle: title,
      lastIssuedNumber: lastStr,
      newNoJilid: nextStr,
      isIssued: _jilidIssued,
      onApproveAndGenerate: () {
        setState(() {
          _jilidIssued = true;
          _lastJilidNumber += 1;
        });
        setLocal(() {});
      },
      onOpenAdminOverride: () => _push(_adminOverrideScreen()),
      onNavTap: _onNavTap,
    ),
  );
}

  Widget _adminOverrideScreen() {
    return StatefulBuilder(
      builder: (context, setLocal) => M52AdminAuditOverrideScreen(
        initialMemoNumber: '008 Memo Mesyuarat Agung',
        auditTrail: _auditTrail,
        onConfirmOverride: (memo, action, reason) {
          setState(() {
            _auditTrail.insert(
              0,
              AuditTrailItem(summary: '$memo $action: $reason'),
            );
          });
          setLocal(() {});
        },
        onNavTap: _onNavTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00ACC1)),
        useMaterial3: true,
      ),
      home: _templateScreen(),
    );
  }
}