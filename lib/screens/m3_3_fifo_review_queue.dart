import 'package:flutter/material.dart';

class QueueSubmission {
  const QueueSubmission({
    required this.title,
    required this.type,
    required this.submittedTimeLabel,
    required this.submittedAt,
    required this.status,
  });

  final String title;
  final String type;
  final String submittedTimeLabel;
  final DateTime submittedAt;
  final String status;
}

class M33FifoReviewQueueScreen extends StatelessWidget {
  const M33FifoReviewQueueScreen({
    super.key,
    required this.submissions,
    required this.onSelectSubmission,
    this.navIndex = 3,
    this.onNavTap,
  });

  final List<QueueSubmission> submissions;
  final void Function(QueueSubmission item) onSelectSubmission;
  final int navIndex;
  final ValueChanged<int>? onNavTap;

  static const Color _cyan = Color(0xFF00ACC1);
  static const Color _cyanSoft = Color(0xFFE0F7FA);
  static const Color _ink = Color(0xFF1E293B);
  static const Color _muted = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _bg = Color(0xFFF8FAFC);

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final ordered = [...submissions]
      ..sort((a, b) => a.submittedAt.compareTo(b.submittedAt));

    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: _cyan,
            padding: EdgeInsets.fromLTRB(18, topPad + 10, 18, 18),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('9:41', style: TextStyle(color: Color(0xFF0F172A), fontSize: 12, fontWeight: FontWeight.w700)),
                    Text('SATS / JPK SAKURA', style: TextStyle(color: Color(0xFF0F172A), fontSize: 11, fontWeight: FontWeight.w700)),
                  ],
                ),
                SizedBox(height: 14),
                Text('Review Queue', style: TextStyle(color: Color(0xFF0F172A), fontSize: 25, fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('Secretary / Treasurer · FIFO review', style: TextStyle(color: Color(0xFF083344), fontSize: 13)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: _cyanSoft, borderRadius: BorderRadius.circular(10)),
                  child: const Text('Ordered by submission time, oldest first (FIFO)', style: TextStyle(color: _ink, fontSize: 13, fontWeight: FontWeight.w500)),
                ),
                const SizedBox(height: 14),
                const Text('SUBMISSIONS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _muted, letterSpacing: 0.6)),
                const SizedBox(height: 8),
                ...ordered.asMap().entries.map((entry) {
                  final idx = entry.key + 1;
                  final item = entry.value;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _border),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => onSelectSubmission(item),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(color: _cyanSoft, shape: BoxShape.circle),
                              child: Text('#$idx', style: const TextStyle(color: Color(0xFF0E7490), fontSize: 12.5, fontWeight: FontWeight.w700)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _ink)),
                                  const SizedBox(height: 2),
                                  Text(item.type, style: const TextStyle(fontSize: 12.5, color: _muted)),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Submitted ${item.submittedTimeLabel}', style: const TextStyle(fontSize: 12, color: _muted)),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                        decoration: BoxDecoration(color: _cyanSoft, borderRadius: BorderRadius.circular(8)),
                                        child: Text(item.status, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF0E7490))),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 6),
                Center(child: Text('${ordered.length} submissions waiting', style: const TextStyle(color: _muted, fontSize: 12.5))),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: navIndex,
        onTap: onNavTap ?? (_) => Navigator.of(context).maybePop(),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.currentIndex, required this.onTap});
  final int currentIndex;
  final ValueChanged<int> onTap;
  static const _items = [
    (Icons.home_outlined, 'Home'),
    (Icons.description_outlined, 'Templates'),
    (Icons.auto_awesome, 'AI Check'),
    (Icons.format_list_bulleted, 'Queue'),
  ];
  @override
  Widget build(BuildContext context) => Container(
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFE2E8F0)))),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              children: List.generate(_items.length, (i) {
                final active = i == currentIndex;
                final color = active ? const Color(0xFF0F172A) : const Color(0xFF64748B);
                return Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    child: Column(children: [
                      Container(height: 3, color: active ? const Color(0xFF00ACC1) : Colors.transparent),
                      const Spacer(),
                      Icon(_items[i].$1, size: 20, color: color),
                      const SizedBox(height: 3),
                      Text(_items[i].$2, style: TextStyle(fontSize: 11, fontWeight: active ? FontWeight.w700 : FontWeight.w500, color: color)),
                      const Spacer(),
                    ]),
                  ),
                );
              }),
            ),
          ),
        ),
      );
}