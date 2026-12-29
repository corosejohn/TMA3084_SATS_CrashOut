import 'package:flutter/material.dart';
import 'package:sats_app/core/theme/app_theme.dart';
import 'package:sats_app/features/status/status_dashboard_service.dart';

/// FR-04: Real-time Status Dashboard & filtered submission list.
class StatusDashboardScreen extends StatefulWidget {
  final StatusDashboardService? service;
  final void Function(SubmissionMap submission)? onViewDetail;

  const StatusDashboardScreen({
    super.key,
    this.service,
    this.onViewDetail,
  });

  @override
  State<StatusDashboardScreen> createState() => _StatusDashboardScreenState();
}

class _StatusDashboardScreenState extends State<StatusDashboardScreen> {
  late final StatusDashboardService _service;

  /// `null` = Dashboard overview; non-null = filtered list view
  /// (`'Paperwork'`, `'Memo'`, `'Treasury'`, or `'All'`).
  String? _activeFilter;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? StatusDashboardService();
  }

  String _headerTitle() {
    switch (_activeFilter) {
      case 'Paperwork':
        return 'Submission Â· Kertas Kerja';
      case 'Memo':
        return 'Submission Â· Memo';
      case 'Treasury':
        return 'Submission Â· Treasury Form';
      case 'All':
        return 'Submission';
      default:
        return 'Dashboard';
    }
  }

  Color _badgeBg(String status) {
    final s = status.toUpperCase();
    if (s.contains('APPROV')) return const Color(0xFFDFF5DF);
    if (s.contains('REJECT')) return const Color(0xFFFBEAEA);
    return const Color(0xFFFFF2CC);
  }

  Color _badgeFg(String status) {
    final s = status.toUpperCase();
    if (s.contains('APPROV')) return const Color(0xFF1F6F38);
    if (s.contains('REJECT')) return SatsColors.errorRed;
    return const Color(0xFF7A5A00);
  }

  @override
  Widget build(BuildContext context) {
    final isListView = _activeFilter != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: isListView
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: SatsColors.darkInk),
                onPressed: () => setState(() => _activeFilter = null),
              )
            : null,
        title: Text(
          _headerTitle(),
          style: const TextStyle(
            color: SatsColors.darkInk,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: SatsColors.primaryAccent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text(
                'SATS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<StatusDashboardSummary>(
        stream: _service.watchSubmissions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError && !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      size: 44,
                      color: SatsColors.errorRed,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Unable to stream submissions right now.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: SatsColors.darkInk,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => setState(() {}),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final summary = snapshot.data ??
              const StatusDashboardSummary(
                totalSubmissions: 0,
                paperworkCount: 0,
                memoCount: 0,
                treasuryCount: 0,
                items: [],
              );

          final filteredItems = isListView
              ? _service.filterByCategory(summary.items, _activeFilter!)
              : summary.items;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Committee pill + avatar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: SatsColors.primaryAccent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'JPK SAKURA COMMITTEE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: SatsColors.darkInk,
                    child: Icon(Icons.person, color: Colors.white, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'WELCOME, JPK SAKURA COMMITTEE',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: SatsColors.darkInk,
                ),
              ),
              const SizedBox(height: 14),

              // Total Submissions summary card
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => setState(() => _activeFilter = 'All'),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 20,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: SatsColors.borderGrey),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x12000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Total Submissions',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: SatsColors.darkInk,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${summary.totalSubmissions}',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF3E2A47),
                        ),
                      ),
                      const Text(
                        'items',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              if (!isListView) ...[
                // Two teal tiles: Official Paperwork & Official Memo
                Row(
                  children: [
                    Expanded(
                      child: _CategoryTile(
                        label: 'Official\nPaperwork',
                        count: summary.paperworkCount,
                        onTap: () => setState(() => _activeFilter = 'Paperwork'),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _CategoryTile(
                        label: 'Official\nMemo',
                        count: summary.memoCount,
                        onTap: () => setState(() => _activeFilter = 'Memo'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Full-width teal tile: Treasury Form
                _TreasuryTile(
                  count: summary.treasuryCount,
                  onTap: () => setState(() => _activeFilter = 'Treasury'),
                ),
              ] else if (filteredItems.isEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 64),
                  alignment: Alignment.center,
                  child: const Text(
                    'No submission yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF3E2A47),
                    ),
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: SatsColors.primaryAccent,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    children: filteredItems.map((SubmissionMap item) {
                      final title = (item['title'] ??
                              item['name'] ??
                              'Untitled Submission')
                          .toString();
                      final dateLabel =
                          (item['dateLabel'] ?? item['submittedAt'] ?? '')
                              .toString();
                      final status =
                          (item['status'] ?? 'UNDER REVIEW').toString();

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: SatsColors.darkInk,
                              ),
                            ),
                            if (dateLabel.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                dateLabel,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                            ],
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _badgeBg(status),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    status.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: _badgeFg(status),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    if (widget.onViewDetail != null) {
                                      widget.onViewDetail!(item);
                                    } else {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text('Viewing $title'),
                                        ),
                                      );
                                    }
                                  },
                                  child: const Text(
                                    'View full detail',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      decoration: TextDecoration.underline,
                                      color: SatsColors.darkInk,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final String label;
  final int count;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.label,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        height: 196,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: SatsColors.primaryAccent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
            Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 44,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Text(
              'items',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TreasuryTile extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const _TreasuryTile({
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 22),
        decoration: BoxDecoration(
          color: SatsColors.primaryAccent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Treasury\nForm',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
            Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 42,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Text(
              'items',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
