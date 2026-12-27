import 'package:flutter/material.dart';

class M35DecisionApprovedScreen extends StatelessWidget {
  const M35DecisionApprovedScreen({
    super.key,
    required this.title,
    required this.summary,
    required this.reviewer,
    required this.decisionTime,
    required this.onGenerateNoJilid,
    required this.onBackToQueue,
    this.navIndex = 3,
    this.onNavTap,
  });

  final String title;
  final String summary;
  final String reviewer;
  final String decisionTime;
  final VoidCallback onGenerateNoJilid;
  final VoidCallback onBackToQueue;
  final int navIndex;
  final ValueChanged<int>? onNavTap;

  static const Color _cyan = Color(0xFF00ACC1);
  static const Color _lime = Color(0xFFB2E53B);
  static const Color _ink = Color(0xFF1E293B);
  static const Color _muted = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _bg = Color(0xFFF8FAFC);

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;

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
                Text('Decision Approved', style: TextStyle(color: Color(0xFF0F172A), fontSize: 25, fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('The applicant has been notified', style: TextStyle(color: Color(0xFF083344), fontSize: 13)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: _lime, borderRadius: BorderRadius.circular(6)),
                    child: const Text('Approved', style: TextStyle(color: Color(0xFF1E293B), fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: _lime, borderRadius: BorderRadius.circular(12)),
                  child: const Text('Approved. Status saved and applicant notified.', style: TextStyle(color: _ink, fontSize: 13.5, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 14),
                _card(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink)),
                      const SizedBox(height: 6),
                      Text(summary, style: const TextStyle(fontSize: 13, color: _muted)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _card(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('DECISION RECORD', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: _muted, letterSpacing: 0.6)),
                      const SizedBox(height: 10),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Reviewer', style: TextStyle(color: _muted)), Text(reviewer, style: const TextStyle(fontWeight: FontWeight.w700, color: _ink))]),
                      const SizedBox(height: 8),
                      const Text('Decision time', style: TextStyle(color: _muted, fontSize: 12.5)),
                      Text(decisionTime, style: const TextStyle(fontWeight: FontWeight.w700, color: _ink)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: onGenerateNoJilid,
                    style: ElevatedButton.styleFrom(backgroundColor: _cyan, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    child: const Text('Generate No. Jilid', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: onBackToQueue,
                    style: OutlinedButton.styleFrom(foregroundColor: _ink, side: const BorderSide(color: _cyan, width: 1.2), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    child: const Text('Back to queue', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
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

  Widget _card(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
        child: child,
      );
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