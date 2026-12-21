import 'package:flutter/material.dart';

class M32ValidationBlockScreen extends StatefulWidget {
  const M32ValidationBlockScreen({
    super.key,
    required this.initialTitle,
    required this.initialAttachment,
    required this.onRetrySubmit,
    required this.onSaveDraft,
    this.navIndex = 1,
    this.onNavTap,
  });

  final String initialTitle;
  final String initialAttachment;
  final void Function(Map<String, String> payload) onRetrySubmit;
  final VoidCallback onSaveDraft;
  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  State<M32ValidationBlockScreen> createState() =>
      _M32ValidationBlockScreenState();
}

class _M32ValidationBlockScreenState extends State<M32ValidationBlockScreen> {
  static const Color _cyan = Color(0xFF00ACC1);
  static const Color _cyanSoft = Color(0xFFE0F7FA);
  static const Color _red = Color(0xFFC62828);
  static const Color _redSoft = Color(0xFFFDECEC);
  static const Color _ink = Color(0xFF1E293B);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _bg = Color(0xFFF8FAFC);

  late final _titleCtrl = TextEditingController(text: widget.initialTitle);
  final _dateCtrl = TextEditingController();
  final _budgetCtrl = TextEditingController();
  late final _attachmentCtrl =
      TextEditingController(text: widget.initialAttachment);
  String _docType = 'Kertas Kerja';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _dateCtrl.dispose();
    _budgetCtrl.dispose();
    _attachmentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPad = MediaQuery.of(context).padding.top;
    final dateMissing = _dateCtrl.text.trim().isEmpty;
    final budgetMissing = _budgetCtrl.text.trim().isEmpty;
    final missingCount = (dateMissing ? 1 : 0) + (budgetMissing ? 1 : 0);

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
                Text('Submit Document', style: TextStyle(color: Color(0xFF0F172A), fontSize: 25, fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('Check the required fields', style: TextStyle(color: Color(0xFF083344), fontSize: 13)),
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
                    decoration: BoxDecoration(color: _cyanSoft, borderRadius: BorderRadius.circular(6)),
                    child: const Text('Draft', style: TextStyle(color: Color(0xFF0E7490), fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 12),
                if (missingCount > 0) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: _redSoft, borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      'Submission blocked. $missingCount required fields are missing.',
                      style: const TextStyle(color: _red, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                _label('Program title'),
                _input(_titleCtrl, error: false),
                const SizedBox(height: 12),
                _label('Program date'),
                _input(_dateCtrl, error: dateMissing, onChanged: (_) => setState(() {})),
                if (dateMissing)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text('Program date is required.', style: TextStyle(color: _red, fontSize: 12)),
                  ),
                const SizedBox(height: 12),
                _label('Document type'),
                DropdownButtonFormField<String>(
                  initialValue: _docType,
                  items: const ['Kertas Kerja', 'Official Memo', 'Treasury Budget Form']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => setState(() => _docType = v!),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _border)),
                  ),
                ),
                const SizedBox(height: 12),
                _label('Estimated budget RM'),
                _input(_budgetCtrl, error: budgetMissing, onChanged: (_) => setState(() {})),
                if (budgetMissing)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text('Estimated budget is required.', style: TextStyle(color: _red, fontSize: 12)),
                  ),
                const SizedBox(height: 12),
                _label('Attachment'),
                _input(_attachmentCtrl, error: false),
                const SizedBox(height: 18),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () {
                      if (missingCount > 0) return;
                      widget.onRetrySubmit({
                        'title': _titleCtrl.text.trim(),
                        'date': _dateCtrl.text.trim(),
                        'type': _docType,
                        'budget': _budgetCtrl.text.trim(),
                        'attachment': _attachmentCtrl.text.trim(),
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _cyan,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Submit', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: widget.onSaveDraft,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _ink,
                      side: const BorderSide(color: _cyan, width: 1.2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Save as Draft', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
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

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _ink)),
      );

  Widget _input(TextEditingController ctrl, {required bool error, ValueChanged<String>? onChanged}) => TextField(
        controller: ctrl,
        onChanged: onChanged,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: error ? _red : _border, width: error ? 1.3 : 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: error ? _red : _cyan, width: 1.5),
          ),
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