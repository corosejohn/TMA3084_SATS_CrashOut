import 'package:flutter/material.dart';

class DocTemplate {
  const DocTemplate({
    required this.title,
    required this.version,
    required this.format,
    required this.category,
  });

  final String title;
  final String version;
  final String format;
  final String category;
}

class M30TemplateLibraryScreen extends StatefulWidget {
  const M30TemplateLibraryScreen({
    super.key,
    required this.onUseTemplate,
    required this.onUploadDraft,
    this.navIndex = 1,
    this.onNavTap,
  });

  final void Function(DocTemplate template) onUseTemplate;
  final void Function(DocTemplate template) onUploadDraft;
  final int navIndex;
  final ValueChanged<int>? onNavTap;

  @override
  State<M30TemplateLibraryScreen> createState() => _M30TemplateLibraryScreenState();
}

class _M30TemplateLibraryScreenState extends State<M30TemplateLibraryScreen> {
  static const _cyan = Color(0xFF00ACC1);
  static const _ink = Color(0xFF1E293B);
  static const _muted = Color(0xFF64748B);
  static const _border = Color(0xFFE2E8F0);
  static const _bg = Color(0xFFF8FAFC);

  final _searchCtrl = TextEditingController();
  String _selectedCategory = 'All';

  static const _categories = ['All', 'Kertas Kerja', 'Memo', 'Treasury'];
  static const _templates = [
    DocTemplate(title: 'Kertas Kerja Program', version: 'Version v3.2', format: 'DOCX', category: 'Kertas Kerja'),
    DocTemplate(title: 'Official Memo', version: 'Version v2.1', format: 'DOCX', category: 'Memo'),
    DocTemplate(title: 'Treasury Budget Form', version: 'Version v1.4', format: 'XLSX', category: 'Treasury'),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = _templates.where((t) {
      final catOk = _selectedCategory == 'All' || t.category == _selectedCategory;
      final qOk = q.isEmpty || t.title.toLowerCase().contains(q) || t.format.toLowerCase().contains(q);
      return catOk && qOk;
    }).toList();

    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          _CyanHeader(title: 'Template Library', subtitle: 'Official forms, always the latest version'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              children: [
                TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search templates',
                    prefixIcon: const Icon(Icons.search, color: _muted, size: 20),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _border)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _cyan, width: 1.4)),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((cat) {
                      final active = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => setState(() => _selectedCategory = cat),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
                            decoration: BoxDecoration(
                              color: active ? _cyan : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: active ? _cyan : _border),
                            ),
                            child: Text(cat, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: active ? Colors.white : _muted)),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                for (final t in filtered) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: _border)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Column(children: [
                              const Icon(Icons.description_outlined, size: 28, color: Color(0xFF334155)),
                              Text(t.format, style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: Color(0xFF334155))),
                            ]),
                            const SizedBox(width: 12),
                            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(t.title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: _ink)),
                              Text(t.version, style: const TextStyle(fontSize: 12.5, color: _muted)),
                            ]),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () => widget.onUseTemplate(t),
                            style: ElevatedButton.styleFrom(backgroundColor: _cyan, foregroundColor: Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                            child: const Text('Use Template', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 44,
                          child: OutlinedButton(
                            onPressed: () => widget.onUploadDraft(t),
                            style: OutlinedButton.styleFrom(foregroundColor: _ink, side: const BorderSide(color: _cyan, width: 1.2), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                            child: const Text('Upload Draft', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomNav(currentIndex: widget.navIndex, onTap: widget.onNavTap ?? (_) {}),
    );
  }
}

class _CyanHeader extends StatelessWidget {
  const _CyanHeader({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        color: const Color(0xFF00ACC1),
        padding: EdgeInsets.fromLTRB(18, MediaQuery.of(context).padding.top + 10, 18, 18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('9:41', style: TextStyle(color: Color(0xFF0F172A), fontSize: 12, fontWeight: FontWeight.w700)),
            Text('SATS / JPK SAKURA', style: TextStyle(color: Color(0xFF0F172A), fontSize: 11, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 14),
          Text(title, style: const TextStyle(color: Color(0xFF0F172A), fontSize: 25, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Color(0xFF083344), fontSize: 13)),
        ]),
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
            child: Row(children: List.generate(_items.length, (i) {
              final active = i == currentIndex;
              final color = active ? const Color(0xFF0F172A) : const Color(0xFF64748B);
              return Expanded(child: InkWell(onTap: () => onTap(i), child: Column(children: [
                Container(height: 3, color: active ? const Color(0xFF00ACC1) : Colors.transparent),
                const Spacer(),
                Icon(_items[i].$1, size: 20, color: color),
                const SizedBox(height: 3),
                Text(_items[i].$2, style: TextStyle(fontSize: 11, fontWeight: active ? FontWeight.w700 : FontWeight.w500, color: color)),
                const Spacer(),
              ])));
            })),
          ),
        ),
      );
}