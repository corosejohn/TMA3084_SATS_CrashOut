import 'package:flutter/material.dart';

class M34ReviewDetailScreen extends StatefulWidget {
  const M34ReviewDetailScreen({
    super.key,
    required this.title,
    required this.meta,
    required this.attachment,
    required this.budgetLabel,
    required this.onApprove,
    required this.onReject,
    required this.onRevisionRequired,
    required this.onPreviewConnectionLoss,
    this.navIndex = 3,
    this.onNavTap,
  });

  final String title;
  final String meta;
  final String attachment;
  final String budgetLabel;
  final void Function(String comment) onApprove;
  final void Function(String comment) onReject;
  final void Function(String comment) onRevisionRequired;
  final void Function(String comment) onPreviewConnectionLoss;
  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  State<M34ReviewDetailScreen> createState() => _M34ReviewDetailScreenState();
}

class _M34ReviewDetailScreenState extends State<M34ReviewDetailScreen> {
  static const Color _cyan = Color(0xFF00ACC1);
  static const Color _cyanSoft = Color(0xFFE0F7FA);
  static const Color _lime = Color(0xFFB2E53B);
  static const Color _red = Color(0xFFC62828);
  static const Color _plum = Color(0xFF36264B);
  static const Color _ink = Color(0xFF1E293B);
  static const Color _muted = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _bg = Color(0xFFF8FAFC);

  final _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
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
                Text('Review Detail', style: TextStyle(color: Color(0xFF0F172A), fontSize: 25, fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('Secretary / Treasurer · Make a decision', style: TextStyle(color: Color(0xFF083344), fontSize: 13)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              children: [
                _card(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: _ink)),
                      const SizedBox(height: 4),
                      Text(widget.meta, style: const TextStyle(fontSize: 12.5, color: _muted)),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: _cyanSoft, borderRadius: BorderRadius.circular(8)),
                        child: const Text('Under Review', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color(0xFF0E7490))),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _card(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('DOCUMENT', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: _muted, letterSpacing: 0.6)),
                      const SizedBox(height: 6),
                      Text(widget.attachment, style: const TextStyle(fontSize: 14, color: _ink)),
                      const SizedBox(height: 4),
                      Text(widget.budgetLabel, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: _ink)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text('Comment', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _ink)),
                const SizedBox(height: 6),
                TextField(
                  controller: _commentCtrl,
                  maxLines: 4,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _border)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _cyan, width: 1.4)),
                  ),
                ),
                const SizedBox(height: 14),
                _btn('Approve', _lime, const Color(0xFF0F172A), () => widget.onApprove(_commentCtrl.text)),
                const SizedBox(height: 10),
                _btn('Reject', _red, Colors.white, () => widget.onReject(_commentCtrl.text)),
                const SizedBox(height: 10),
                _btn('Revision Required', _plum, Colors.white, () => widget.onRevisionRequired(_commentCtrl.text)),
                const SizedBox(height: 10),
                Center(
                  child: TextButton(
                    onPressed: () => widget.onPreviewConnectionLoss(_commentCtrl.text),
                    child: const Text('Preview connection loss', style: TextStyle(color: _ink, fontSize: 13)),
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

  Widget _card(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
        child: child,
      );

  Widget _btn(String label, Color bg, Color fg, VoidCallback onPressed) => SizedBox(
        height: 44,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(backgroundColor: bg, foregroundColor: fg, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
          child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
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