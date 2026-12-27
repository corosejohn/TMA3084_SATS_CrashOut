import 'package:flutter/material.dart';

class AuditTrailItem {
  const AuditTrailItem({required this.summary});
  final String summary;
}

class M52AdminAuditOverrideScreen extends StatefulWidget {
  const M52AdminAuditOverrideScreen({
    super.key,
    required this.initialMemoNumber,
    required this.auditTrail,
    required this.onConfirmOverride,
    this.navIndex = 3,
    this.onNavTap,
  });

  final String initialMemoNumber;
  final List<AuditTrailItem> auditTrail;
  final void Function(String memoNumber, String action, String reason)
      onConfirmOverride;
  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  State<M52AdminAuditOverrideScreen> createState() =>
      _M52AdminAuditOverrideScreenState();
}

class _M52AdminAuditOverrideScreenState
    extends State<M52AdminAuditOverrideScreen> {
  static const Color _cyan = Color(0xFF00ACC1);
  static const Color _cyanSoft = Color(0xFFE0F7FA);
  static const Color _red = Color(0xFFC62828);
  static const Color _ink = Color(0xFF1E293B);
  static const Color _muted = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _bg = Color(0xFFF8FAFC);

  late final _memoCtrl = TextEditingController(text: widget.initialMemoNumber);
  final _reasonCtrl =
      TextEditingController(text: 'Event cancelled before public release.');
  String _action = 'Void';

  @override
  void dispose() {
    _memoCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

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
                Text('Admin Audit Override', style: TextStyle(color: Color(0xFF0F172A), fontSize: 25, fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('Admin only · Protected memo records', style: TextStyle(color: Color(0xFF083344), fontSize: 13)),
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
                  child: const Text('Only authorised Admin roles. Every change is logged.', style: TextStyle(color: _ink, fontSize: 13, fontWeight: FontWeight.w500)),
                ),
                const SizedBox(height: 14),
                const Text('Memo number', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _ink)),
                const SizedBox(height: 6),
                TextField(
                  controller: _memoCtrl,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _border)),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Action', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _ink)),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _action,
                  items: const ['Void', 'Delete', 'Reassign']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _action = v!),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _border)),
                  ),
                ),
                const SizedBox(height: 4),
                const Text('Options: Void · Delete · Reassign', style: TextStyle(fontSize: 11.5, color: _muted)),
                const SizedBox(height: 12),
                const Text('Reason *', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _ink)),
                const SizedBox(height: 6),
                TextField(
                  controller: _reasonCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _border)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_reasonCtrl.text.trim().isEmpty) return;
                      widget.onConfirmOverride(_memoCtrl.text.trim(), _action, _reasonCtrl.text.trim());
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: _red, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                    child: const Text('Confirm Override', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 18),
                const Text('Audit trail', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: _ink)),
                const SizedBox(height: 8),
                ...widget.auditTrail.map(
                  (item) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: _border)),
                    child: Text(item.summary, style: const TextStyle(fontSize: 13, color: _ink, height: 1.35)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: widget.navIndex,
        onTap: widget.onNavTap ?? (_) => Navigator.of(context).maybePop(),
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