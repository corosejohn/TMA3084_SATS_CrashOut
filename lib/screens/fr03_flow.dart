import 'package:flutter/material.dart';

import 'ai_pre_verification_screen.dart';
import 'm3_0_template_library.dart';
import 'm3_1_submit_document.dart';
import 'm3_2_validation_block.dart';
import 'm3_3_fifo_review_queue.dart';
import 'm3_4_review_detail.dart';
import 'm3_5_decision_approved.dart';
import 'm3_6_decision_rejected.dart';
import 'm3_7_decision_revision.dart';

/// Wires FR-02 (AiPreVerificationScreen) and FR-03 (M30–M37) to shared
/// in-memory FIFO queue state and working bottom-navigation tabs.
class Fr03Flow {
  static const String _queueRouteName = '/fr03-queue';

  static final ValueNotifier<List<QueueSubmission>> _queue =
      ValueNotifier<List<QueueSubmission>>([
        QueueSubmission(
          title: 'Sakura Kenyalang 2026',
          type: 'Kertas Kerja',
          submittedTimeLabel: '10 Dec 2026, 9:15 AM',
          submittedAt: DateTime(2026, 12, 10, 9, 15),
          status: 'Pending',
        ),
        QueueSubmission(
          title: 'Anggaran Majlis Makan Malam',
          type: 'Treasury Budget Form',
          submittedTimeLabel: '11 Dec 2026, 2:40 PM',
          submittedAt: DateTime(2026, 12, 11, 14, 40),
          status: 'Pending',
        ),
        QueueSubmission(
          title: 'Kertas Kerja: Sakura Showcase 2026',
          type: 'Kertas Kerja',
          submittedTimeLabel: '12 Dec 2026, 10:00 AM',
          submittedAt: DateTime(2026, 12, 12, 10, 0),
          status: 'Under Review',
        ),
      ]);

  static final Map<String, ({String attachment, String budget})>
  _detailsByTitle = {
    'Sakura Kenyalang 2026': (
      attachment: 'sakura_kenyalang_v2.docx',
      budget: 'RM 3,200.00',
    ),
    'Anggaran Majlis Makan Malam': (
      attachment: 'anggaran_makan_malam.xlsx',
      budget: 'RM 1,850.00',
    ),
    'Kertas Kerja: Sakura Showcase 2026': (
      attachment: 'sakura_showcase_2026.pdf',
      budget: 'RM 3,450.00',
    ),
  };

  /// Opens FR-02 AI Pre-Verification with Submit wired into FR-03.
  static void openAiCheck(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => AiPreVerificationScreen(
          onSubmitDocument: () => openSubmit(ctx),
          onViewHistory: () {
            ScaffoldMessenger.of(ctx).showSnackBar(
              const SnackBar(
                content: Text('3 recent AI checks found (demo history).'),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Opens FR-03 M30 Template Library.
  static void openTemplates(BuildContext context) {
    Navigator.of(context).push(_buildTemplatesRoute());
  }

  /// Opens FR-03 M31 Submit Document directly.
  static void openSubmit(BuildContext context, {String? fromTemplate}) {
    if (fromTemplate != null && fromTemplate.isNotEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Using template: $fromTemplate')));
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => M31SubmitDocumentScreen(
          navIndex: 1,
          onNavTap: (i) =>
              _handleNavTap(ctx, i, currentIndex: 1, isSubScreen: true),
          onSubmit: (payload) => _recordSubmissionAndOpenQueue(ctx, payload),
          onSaveDraft: (payload) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              SnackBar(content: Text('Draft saved: ${payload['title'] ?? ''}')),
            );
          },
          onValidationBlocked: (_) => _openValidationBlock(ctx),
        ),
      ),
    );
  }

  /// Opens FR-03 M33 FIFO Review Queue.
  static void openQueue(
    BuildContext context, {
    String reviewerRole = 'Secretary / Treasurer',
  }) {
    Navigator.of(context).push(_buildQueueRoute(reviewerRole: reviewerRole));
  }

  /// Opens M34 Review Detail for the main Sakura Showcase item (or first item).
  static void openSampleReview(
    BuildContext context, {
    String reviewerRole = 'Secretary / Treasurer',
  }) {
    final item =
        _findByTitle('Kertas Kerja: Sakura Showcase 2026') ??
        _queue.value.first;
    _openReviewDetail(context, item, reviewerRole: reviewerRole);
  }

  /// Opens M34 Review Detail from a Firestore Map (FR-04 / FR-09 handoff).
  static void openReviewFromMap(
    BuildContext context,
    Map<String, dynamic> map, {
    String reviewerRole = 'Secretary / Treasurer',
  }) {
    final title = (map['title'] ?? map['name'] ?? 'Untitled Submission')
        .toString();
    final type = (map['type'] ?? map['category'] ?? 'Kertas Kerja').toString();
    final submittedLabel =
        (map['dateLabel'] ?? map['submittedAt'] ?? 'Submitted recently')
            .toString();
    final attachment = (map['fileName'] ?? map['attachment'] ?? 'document.pdf')
        .toString();
    final budgetRaw = (map['budget'] ?? 'RM 0.00').toString();

    _detailsByTitle[title] = (
      attachment: attachment,
      budget: budgetRaw.startsWith('RM') ? budgetRaw : 'RM $budgetRaw',
    );

    final item =
        _findByTitle(title) ??
        QueueSubmission(
          title: title,
          type: type,
          submittedTimeLabel: submittedLabel,
          submittedAt: DateTime.now(),
          status: (map['status'] ?? 'Under Review').toString(),
        );

    _openReviewDetail(context, item, reviewerRole: reviewerRole);
  }

  /// Direct shortcuts for decision preview cards/chips on Home.
  static void openApprovedSample(
    BuildContext context, {
    String reviewerRole = 'Treasurer',
  }) {
    final item =
        _findByTitle('Kertas Kerja: Sakura Showcase 2026') ??
        _queue.value.first;
    _openApproved(context, item, '', reviewerRole: reviewerRole);
  }

  static void openRejectSample(BuildContext context) {
    final item =
        _findByTitle('Kertas Kerja: Sakura Showcase 2026') ??
        _queue.value.first;
    _openReject(context, item);
  }

  static void openRevisionSample(BuildContext context) {
    final item =
        _findByTitle('Kertas Kerja: Sakura Showcase 2026') ??
        _queue.value.first;
    _openRevision(context, item);
  }

  static QueueSubmission? _findByTitle(String title) {
    for (final s in _queue.value) {
      if (s.title == title) return s;
    }
    return null;
  }

  static Route<void> _buildTemplatesRoute() {
    return MaterialPageRoute(
      builder: (ctx) => M30TemplateLibraryScreen(
        navIndex: 1,
        onNavTap: (i) => _handleNavTap(ctx, i, currentIndex: 1),
        onUseTemplate: (template) => openSubmit(
          ctx,
          fromTemplate: '${template.title} (${template.version})',
        ),
        onUploadDraft: (template) =>
            openSubmit(ctx, fromTemplate: 'Draft for ${template.title}'),
      ),
    );
  }

  static void _openValidationBlock(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => M32ValidationBlockScreen(
          initialTitle: 'Sakura Showcase 2026',
          initialAttachment: 'kertas_kerja_v3.docx',
          navIndex: 1,
          onNavTap: (i) =>
              _handleNavTap(ctx, i, currentIndex: 1, isSubScreen: true),
          onRetrySubmit: (payload) =>
              _recordSubmissionAndOpenQueue(ctx, payload),
          onSaveDraft: () {
            ScaffoldMessenger.of(ctx).showSnackBar(
              const SnackBar(content: Text('Draft saved locally.')),
            );
          },
        ),
      ),
    );
  }

  static void _recordSubmissionAndOpenQueue(
    BuildContext context,
    Map<String, String> payload,
  ) {
    final title = (payload['title']?.trim().isNotEmpty ?? false)
        ? payload['title']!.trim()
        : 'Untitled Submission';
    final type = (payload['type']?.trim().isNotEmpty ?? false)
        ? payload['type']!.trim()
        : 'Kertas Kerja';
    final budgetRaw = payload['budget']?.trim() ?? '';
    final attachment = (payload['attachment']?.trim().isNotEmpty ?? false)
        ? payload['attachment']!.trim()
        : 'document.docx';

    final now = DateTime.now();
    _detailsByTitle[title] = (
      attachment: attachment,
      budget: budgetRaw.isEmpty
          ? 'RM 0.00'
          : (budgetRaw.startsWith('RM') ? budgetRaw : 'RM $budgetRaw'),
    );

    _queue.value = [
      ..._queue.value,
      QueueSubmission(
        title: title,
        type: type,
        submittedTimeLabel: _formatTime(now),
        submittedAt: now,
        status: 'Pending',
      ),
    ];

    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    nav.popUntil((r) => r.isFirst);
    nav.push(_buildQueueRoute());
    messenger.showSnackBar(
      SnackBar(content: Text('Submitted "$title" to review queue.')),
    );
  }

  static Route<void> _buildQueueRoute({
    String reviewerRole = 'Secretary / Treasurer',
  }) {
    return MaterialPageRoute(
      settings: const RouteSettings(name: _queueRouteName),
      builder: (_) => ValueListenableBuilder<List<QueueSubmission>>(
        valueListenable: _queue,
        builder: (ctx, items, _) => M33FifoReviewQueueScreen(
          submissions: items,
          navIndex: 3,
          onNavTap: (i) => _handleNavTap(ctx, i, currentIndex: 3),
          onSelectSubmission: (item) =>
              _openReviewDetail(ctx, item, reviewerRole: reviewerRole),
        ),
      ),
    );
  }

  static void _openReviewDetail(
    BuildContext context,
    QueueSubmission item, {
    String reviewerRole = 'Secretary / Treasurer',
  }) {
    final details =
        _detailsByTitle[item.title] ??
        (attachment: 'kertas_kerja_v3.docx', budget: 'RM 2,400.00');

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => M34ReviewDetailScreen(
          title: item.title,
          meta: '${item.type} · Submitted ${item.submittedTimeLabel}',
          attachment: details.attachment,
          budgetLabel: 'Estimated budget: ${details.budget}',
          navIndex: 3,
          onNavTap: (i) =>
              _handleNavTap(ctx, i, currentIndex: 3, isSubScreen: true),
          onApprove: (comment) {
            _updateStatus(item, 'Approved');
            _openApproved(ctx, item, comment, reviewerRole: reviewerRole);
          },
          onReject: (_) => _openReject(ctx, item),
          onRevisionRequired: (_) => _openRevision(ctx, item),
          onPreviewConnectionLoss: (_) {
            ScaffoldMessenger.of(ctx).showSnackBar(
              const SnackBar(
                content: Text('Connection lost — decision not saved.'),
              ),
            );
          },
        ),
      ),
    );
  }

  static void _openApproved(
    BuildContext context,
    QueueSubmission item,
    String comment, {
    String reviewerRole = 'Secretary / Treasurer',
  }) {
    final summaryText = comment.trim().isNotEmpty
        ? comment.trim()
        : '${item.type} approved to proceed to No. Jilid generation.';

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => M35DecisionApprovedScreen(
          title: item.title,
          summary: summaryText,
          reviewer: reviewerRole,
          decisionTime: _formatTime(DateTime.now()),
          navIndex: 3,
          onNavTap: (i) =>
              _handleNavTap(ctx, i, currentIndex: 3, isSubScreen: true),
          onGenerateNoJilid: () {
            ScaffoldMessenger.of(ctx).showSnackBar(
              const SnackBar(
                content: Text('No. Jilid generated: JPK/SAKURA/2026/014'),
              ),
            );
          },
          onBackToQueue: () {
            Navigator.of(
              ctx,
            ).popUntil((r) => r.settings.name == _queueRouteName || r.isFirst);
          },
        ),
      ),
    );
  }

  static void _openReject(BuildContext context, QueueSubmission item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => M36DecisionRejectedScreen(
          title: item.title,
          meta: '${item.type} · Submitted ${item.submittedTimeLabel}',
          navIndex: 3,
          onNavTap: (i) =>
              _handleNavTap(ctx, i, currentIndex: 3, isSubScreen: true),
          onConfirmReject: (reason) {
            _updateStatus(item, 'Rejected');
            final messenger = ScaffoldMessenger.of(ctx);
            Navigator.of(
              ctx,
            ).popUntil((r) => r.settings.name == _queueRouteName || r.isFirst);
            messenger.showSnackBar(
              SnackBar(content: Text('Rejected: $reason')),
            );
          },
          onCancel: () => Navigator.of(ctx).pop(),
        ),
      ),
    );
  }

  static void _openRevision(BuildContext context, QueueSubmission item) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => M37DecisionRevisionScreen(
          title: item.title,
          meta: item.submittedTimeLabel,
          onSendRevisionRequest: (_) {
            _updateStatus(item, 'Revision');
            final messenger = ScaffoldMessenger.of(ctx);
            Navigator.of(
              ctx,
            ).popUntil((r) => r.settings.name == _queueRouteName || r.isFirst);
            messenger.showSnackBar(
              SnackBar(
                content: Text('Revision request sent for "${item.title}".'),
              ),
            );
          },
          onCancel: () => Navigator.of(ctx).pop(),
        ),
      ),
    );
  }

  static void _updateStatus(QueueSubmission target, String newStatus) {
    _queue.value = _queue.value.map((s) {
      if (identical(s, target) ||
          (s.title == target.title && s.submittedAt == target.submittedAt)) {
        return QueueSubmission(
          title: s.title,
          type: s.type,
          submittedTimeLabel: s.submittedTimeLabel,
          submittedAt: s.submittedAt,
          status: newStatus,
        );
      }
      return s;
    }).toList();
  }

  static void _handleNavTap(
    BuildContext context,
    int index, {
    required int currentIndex,
    bool isSubScreen = false,
  }) {
    if (index == currentIndex && !isSubScreen) return;
    final nav = Navigator.of(context);
    if (index == 0) {
      nav.popUntil((r) => r.isFirst);
    } else if (index == 1) {
      nav.popUntil((r) => r.isFirst);
      nav.push(_buildTemplatesRoute());
    } else if (index == 2) {
      openAiCheck(context);
    } else if (index == 3) {
      nav.popUntil((r) => r.isFirst);
      nav.push(_buildQueueRoute());
    }
  }

  static String _formatTime(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final mm = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}, $h12:$mm $period';
  }
}
