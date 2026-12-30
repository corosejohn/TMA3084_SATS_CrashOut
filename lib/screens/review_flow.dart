import 'package:flutter/material.dart';
import 'm3_1_submit_document.dart';
import 'm3_2_validation_block.dart';
import 'm3_3_fifo_review_queue.dart';
import 'm3_4_review_detail.dart';
import 'm3_5_decision_approved.dart';
import 'm3_6_decision_rejected.dart';
import 'm3_7_decision_revision.dart';
import 'm3_8_applicant_feedback.dart';
import 'm3_9_no_network.dart';
import 'm5_1_memo_approval.dart';
import 'm5_2_admin_audit_override.dart';

// Demo wiring for FR-03 and FR-05 using sample data. Nothing is saved.
const _title = 'Sakura Showcase 2026';
const _meta = 'Kertas Kerja - 12 Dec 2026';

void _push(BuildContext c, WidgetBuilder b) =>
    Navigator.push(c, MaterialPageRoute(builder: b));

void _notice(BuildContext c, String text) => ScaffoldMessenger.of(c)
    .showSnackBar(SnackBar(content: Text('$text (demo only)')));

Widget submitFlow() => Builder(
  builder: (c) => M31SubmitDocumentScreen(
    onSubmit: (_) => _notice(c, 'Document submitted'),
    onSaveDraft: (_) => _notice(c, 'Draft saved'),
    onValidationBlocked: (_) => _push(
      c,
          (c2) => M32ValidationBlockScreen(
        initialTitle: _title,
        initialAttachment: 'kertas_kerja_v3.docx',
        onRetrySubmit: (_) => _notice(c2, 'Document submitted'),
        onSaveDraft: () => _notice(c2, 'Draft saved'),
      ),
    ),
  ),
);

Widget queueFlow() => Builder(
  builder: (c) => M33FifoReviewQueueScreen(
    submissions: [
      QueueSubmission(
          title: _title,
          type: 'Kertas Kerja',
          submittedTimeLabel: '10:00 AM',
          submittedAt: DateTime(2026, 12, 12, 10),
          status: 'Submitted'),
      QueueSubmission(
          title: 'Anggaran Majlis Makan Malam',
          type: 'Treasury Budget Form',
          submittedTimeLabel: '10:05 AM',
          submittedAt: DateTime(2026, 12, 12, 10, 5),
          status: 'Submitted'),
    ],
    onSelectSubmission: (_) => _push(c, (_) => detailFlow()),
  ),
);

Widget detailFlow() => Builder(
  builder: (c) => M34ReviewDetailScreen(
    title: _title,
    meta: _meta,
    attachment: 'kertas_kerja_v3.docx',
    budgetLabel: 'Budget RM 2,400.00',
    onApprove: (_) => _push(
      c,
          (c2) => M35DecisionApprovedScreen(
        title: _title,
        summary: _meta,
        reviewer: 'Secretary / Treasurer',
        decisionTime: '12 Dec 2026, 10:15 AM',
        onGenerateNoJilid: () => _push(c2, (_) => memoFlow()),
        onBackToQueue: () => Navigator.pop(c2),
      ),
    ),
    onReject: (_) => _push(
      c,
          (c2) => M36DecisionRejectedScreen(
        title: _title,
        meta: _meta,
        onConfirmReject: (_) => _notice(c2, 'Rejected'),
        onCancel: () => Navigator.pop(c2),
      ),
    ),
    onRevisionRequired: (_) => _push(c, (_) => revisionFlow()),
    onPreviewConnectionLoss: (comment) => _push(
      c,
          (c2) => M39NoNetworkScreen(
        title: _title,
        initialComment: comment,
        onRevisionRequired: (_) => _push(c2, (_) => revisionFlow()),
        onRetry: (_) => Navigator.pop(c2),
      ),
    ),
  ),
);

Widget revisionFlow() => Builder(
  builder: (c) => M37DecisionRevisionScreen(
    title: _title,
    meta: _meta,
    onCancel: () => Navigator.pop(c),
    onSendRevisionRequest: (comment) => _push(
      c,
          (c2) => M38ApplicantFeedbackScreen(
        title: _title,
        meta: _meta,
        reviewerComment: comment,
        onEditAndResubmit: () => _push(c2, (_) => submitFlow()),
      ),
    ),
  ),
);

Widget memoFlow() {
  var issued = false;
  return StatefulBuilder(
    builder: (c, setState) => M51MemoApprovalScreen(
      memoTitle: 'Memo Mesyuarat Agung',
      lastIssuedNumber: '007',
      newNoJilid: '008',
      isIssued: issued,
      onApproveAndGenerate: () => setState(() => issued = true),
      onOpenAdminOverride: () => _push(
        c,
            (c2) => M52AdminAuditOverrideScreen(
          initialMemoNumber: '008',
          auditTrail: const [
            AuditTrailItem(summary: 'Sample: 005 voided, event cancelled'),
          ],
          onConfirmOverride: (n, action, _) => _notice(c2, '$action $n'),
        ),
      ),
    ),
  );
}