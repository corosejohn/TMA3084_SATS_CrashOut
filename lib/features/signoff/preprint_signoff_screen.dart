import 'package:flutter/material.dart';
import 'package:sats_app/core/theme/app_theme.dart';
import 'package:sats_app/features/signoff/preprint_signoff_service.dart';

/// FR-09: President Digital Pre-print Sign-off queue and print confirmation.
class PreprintSignoffScreen extends StatefulWidget {
  final PreprintSignoffService? service;
  final String presidentName;
  final void Function(SignoffMap item)? onViewDetail;

  const PreprintSignoffScreen({
    super.key,
    this.service,
    this.presidentName = 'President',
    this.onViewDetail,
  });

  @override
  State<PreprintSignoffScreen> createState() => _PreprintSignoffScreenState();
}

class _PreprintSignoffScreenState extends State<PreprintSignoffScreen> {
  late final PreprintSignoffService _service;
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? PreprintSignoffService();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openConfirmationSheet(SignoffMap item) async {
    final docId = (item['id'] ?? '').toString();
    final title = (item['title'] ?? item['name'] ?? 'Untitled Document').toString();
    final fileName = (item['fileName'] ?? '$title.pdf').toString();
    final sizeLabel = (item['fileSize'] ?? '2.4 MB').toString();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: SatsColors.primaryAccent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.picture_as_pdf_outlined,
                      size: 30,
                      color: SatsColors.darkInk,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: SatsColors.darkInk,
                            ),
                          ),
                          Text(
                            '$fileName  •  $sizeLabel',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDFF5DF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'APPROVED (3/3)',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1F6F38),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Do you want to print out this document?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: SatsColors.darkInk,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SatsColors.primaryAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: _isConfirming
                      ? null
                      : () async {
                          setState(() => _isConfirming = true);
                          try {
                            if (docId.isNotEmpty) {
                              await _service.confirmPreprintSignoff(
                                documentId: docId,
                                presidentName: widget.presidentName,
                              );
                            }
                            if (!mounted) return;
                              if (sheetContext.mounted) {
                                if (sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                              }
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Pre-print sign-off confirmed for $title.',
                                ),
                              ),
                            );
                          } catch (_) {
                            if (!mounted) return;
                              if (!sheetContext.mounted) return;
                                Navigator.of(sheetContext).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Could not confirm sign-off offline. Try again.',
                                ),
                              ),
                            );
                          } finally {
                            if (mounted) {
                              setState(() => _isConfirming = false);
                            }
                          }
                        },
                  child: const Text(
                    'Print',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SatsColors.darkInk,
                    side: const BorderSide(color: SatsColors.primaryAccent),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Approval',
          style: TextStyle(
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
      body: StreamBuilder<PreprintQueueSummary>(
        stream: _service.watchQueue(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final summary = snapshot.data ??
              const PreprintQueueSummary(
                queueTotal: 0,
                awaitingPreApproval: 0,
                readyToPrint: 0,
                pendingReviews: 0,
                items: [],
              );

          final filtered = _service.filterItems(summary.items, _query);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: SatsColors.primaryAccent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'PRESIDENT',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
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
              const SizedBox(height: 14),

              // 2x2 KPI summary grid
              Row(
                children: [
                  Expanded(
                    child: _MetricPillCard(
                      label: 'Queue Total',
                      count: summary.queueTotal,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricPillCard(
                      label: 'Awaiting Pre-Approval',
                      count: summary.awaitingPreApproval,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _MetricPillCard(
                      label: 'Ready to Print',
                      count: summary.readyToPrint,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricPillCard(
                      label: 'Pending Reviews',
                      count: summary.pendingReviews,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Search bar
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search documents',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: SatsColors.borderGrey),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: SatsColors.borderGrey),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Teal queue container
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: SatsColors.primaryAccent,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: filtered.isEmpty
                    ? Container(
                        padding: const EdgeInsets.symmetric(vertical: 36),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text(
                          'No documents in queue.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: SatsColors.darkInk,
                          ),
                        ),
                      )
                    : Column(
                        children: filtered.map((SignoffMap item) {
                          final title = (item['title'] ??
                                  item['name'] ??
                                  'Untitled Document')
                              .toString();
                          final dateLabel = (item['dateLabel'] ??
                                  item['submittedAt'] ??
                                  '')
                              .toString();
                          final status =
                              (item['status'] ?? 'UNDER REVIEW').toString();
                          final stage =
                              (item['approvalStage'] ?? '2/3').toString();
                          final isApproved = status.toUpperCase().contains('APPROV') ||
                              stage.contains('3/3');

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
                                  const SizedBox(height: 2),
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isApproved
                                            ? const Color(0xFFDFF5DF)
                                            : const Color(0xFFFFF2CC),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${status.toUpperCase()} ($stage)',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: isApproved
                                              ? const Color(0xFF1F6F38)
                                              : const Color(0xFF7A5A00),
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        if (isApproved) {
                                          _openConfirmationSheet(item);
                                        } else if (widget.onViewDetail != null) {
                                          widget.onViewDetail!(item);
                                        } else {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text('Reviewing $title'),
                                            ),
                                          );
                                        }
                                      },
                                      child: Text(
                                        isApproved
                                            ? 'Ready to Print'
                                            : 'View full detail',
                                        style: const TextStyle(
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
          );
        },
      ),
    );
  }
}

class _MetricPillCard extends StatelessWidget {
  final String label;
  final int count;

  const _MetricPillCard({
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SatsColors.borderGrey),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.black54,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$count',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: SatsColors.darkInk,
            ),
          ),
        ],
      ),
    );
  }
}