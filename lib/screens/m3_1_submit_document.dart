import 'package:flutter/material.dart';

class M31SubmitDocumentScreen extends StatefulWidget {
  const M31SubmitDocumentScreen({
    super.key,
    required this.onSubmit,
    required this.onSaveDraft,
    required this.onValidationBlocked,
    this.navIndex = 1,
    this.onNavTap,
  });

  final void Function(Map<String, String> payload) onSubmit;
  final void Function(Map<String, String> payload) onSaveDraft;
  final void Function(List<String> missingFields) onValidationBlocked;
  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  State<M31SubmitDocumentScreen> createState() => _M31SubmitDocumentScreenState();
}

class _M31SubmitDocumentScreenState extends State<M31SubmitDocumentScreen> {
  static const Color _cyan = Color(0xFF00ACC1);
  static const Color _cyanSoft = Color(0xFFE0F7FA);
  static const Color _ink = Color(0xFF1E293B);
  static const Color _muted = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _bg = Color(0xFFF8FAFC);

  final _titleCtrl = TextEditingController(text: 'Sakura Showcase 2026');
  final _dateCtrl = TextEditingController(text: '12 Dec 2026');
  final _budgetCtrl = TextEditingController(text: '2,400.00');
  final _attachmentCtrl = TextEditingController(text: 'kertas_kerja_v3.docx');
  String _docType = 'Kertas Kerja';

  @override
  void dispose() {
    _titleCtrl.dispose();
    _dateCtrl.dispose();
    _budgetCtrl.dispose();
    _attachmentCtrl.dispose();
    super.dispose();
  }

  Map<String, String> _payload() => {
        'title': _titleCtrl.text.trim(),
        'date': _dateCtrl.text.trim(),
        'type': _docType,
        'budget': _budgetCtrl.text.trim(),
        'attachment': _attachmentCtrl.text.trim(),
      };

  void _handleSubmit() {
    final missing = <String>[];
    if (_dateCtrl.text.trim().isEmpty) missing.add('Program date');
    if (_budgetCtrl.text.trim().isEmpty) missing.add('Estimated budget');
    if (missing.isNotEmpty) {
      widget.onValidationBlocked(missing);
      return;
    }
    widget.onSubmit(_payload());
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
                Text('Submit Document', style: TextStyle(color: Color(0xFF0F172A), fontSize: 25, fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('Prepare your program submission', style: TextStyle(color: Color(0xFF083344), fontSize: 13)),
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
                const SizedBox(height: 14),
                _fieldLabel('Program title'),
                _input(_titleCtrl),
                const SizedBox(height: 12),
                _fieldLabel('Program date'),
                _input(_dateCtrl),
                const SizedBox(height: 12),
                _fieldLabel('Document type'),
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
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _cyan, width: 1.4)),
                  ),
                ),
                const SizedBox(height: 12),
                _fieldLabel('Estimated budget RM'),
                _input(_budgetCtrl),
                const SizedBox(height: 12),
                _fieldLabel('Attachment'),
                _input(_attachmentCtrl),
                const SizedBox(height: 18),
                SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: _handleSubmit,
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
                    onPressed: () => widget.onSaveDraft(_payload()),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _ink,
                      side: const BorderSide(color: _cyan, width: 1.2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Save as Draft', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 10),
                Center(
                  child: TextButton(
                    onPressed: () {
                      _dateCtrl.clear();
                      _budgetCtrl.clear();
                      widget.onValidationBlocked(['Program date', 'Estimated budget']);
                    },
                    child: const Text('Test empty-field submission', style: TextStyle(color: _muted, fontSize: 12.5)),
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

  Widget _fieldLabel(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: _ink)),
      );

  Widget _input(TextEditingController ctrl) => TextField(
        controller: ctrl,
        style: const TextStyle(fontSize: 14, color: _ink),
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _border)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _cyan, width: 1.4)),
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
  Widget build(BuildContext context) {
    return Container(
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
                  child: Column(
                    children: [
                      Container(height: 3, color: active ? const Color(0xFF00ACC1) : Colors.transparent),
                      const Spacer(),
                      Icon(_items[i].$1, size: 20, color: color),
                      const SizedBox(height: 3),
                      Text(_items[i].$2, style: TextStyle(fontSize: 11, fontWeight: active ? FontWeight.w700 : FontWeight.w500, color: color)),
                      const Spacer(),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}