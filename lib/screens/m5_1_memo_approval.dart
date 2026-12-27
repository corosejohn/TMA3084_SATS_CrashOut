import 'package:flutter/material.dart';

class M51MemoApprovalScreen extends StatelessWidget {
  const M51MemoApprovalScreen({
    super.key,
    required this.memoTitle,
    required this.lastIssuedNumber,
    required this.newNoJilid,
    required this.isIssued,
    required this.onApproveAndGenerate,
    required this.onOpenAdminOverride,
    this.navIndex = 3,
    this.onNavTap,
  });

  final String memoTitle;
  final String lastIssuedNumber;
  final String newNoJilid;
  final bool isIssued;
  final VoidCallback onApproveAndGenerate;
  final VoidCallback onOpenAdminOverride;
  final int navIndex;
  final ValueChanged<int>? onNavTap;

  static const Color _cyan = Color(0xFF00ACC1);
  static const Color _lime = Color(0xFFB2E53B);
  static const Color _plum = Color(0xFF36264B);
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
                Text('Memo Approval', style: TextStyle(color: Color(0xFF0F172A), fontSize: 25, fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('Automatic No. Jilid assignment', style: TextStyle(color: Color(0xFF083344), fontSize: 13)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('MEMO', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: _muted, letterSpacing: 0.6)),
                      const SizedBox(height: 4),
                      Text(memoTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: _lime, borderRadius: BorderRadius.circular(6)),
                        child: const Text('Approved', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: _ink)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Last issued number $lastIssuedNumber', style: const TextStyle(fontSize: 12.5, color: _muted)),
                      const SizedBox(height: 12),
                      const Text('New No. Jilid', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _ink)),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(newNoJilid, style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: _plum)),
                          const Icon(Icons.lock_outline, size: 24, color: _plum),
                        ],
                      ),
                      const SizedBox(height: 6),
                      const Text('Assigned automatically, locked, never reused', style: TextStyle(fontSize: 12, color: _muted)),
                    ],
                  ),
                ),
                if (isIssued) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: _lime, borderRadius: BorderRadius.circular(12)),
                    child: const Text('Number issued and saved to the memo record.', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: _ink)),
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: isIssued ? null : onApproveAndGenerate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE2E8F0),
                      foregroundColor: _muted,
                      disabledBackgroundColor: const Color(0xFFE2E8F0),
                      disabledForegroundColor: _muted,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Approve & Generate No. Jilid', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: onOpenAdminOverride,
                    child: const Text('Admin audit override', style: TextStyle(color: _ink, fontSize: 12.5)),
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