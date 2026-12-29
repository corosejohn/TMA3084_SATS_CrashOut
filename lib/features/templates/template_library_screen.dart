import 'package:flutter/material.dart';
import 'package:sats_app/core/theme/app_theme.dart';
import 'package:sats_app/features/templates/template_library_service.dart';

/// FR-02 (Corina, 103739): Template Library Screen styled
/// 24-hour cache status, search/category filters and offline retry.
class TemplateLibraryScreen extends StatefulWidget {
  final TemplateLibraryService? service;
  final void Function(TemplateMap template)? onUseTemplate;
  final void Function(TemplateMap template)? onUploadDraft;

  const TemplateLibraryScreen({
    super.key,
    this.service,
    this.onUseTemplate,
    this.onUploadDraft,
  });

  @override
  State<TemplateLibraryScreen> createState() => _TemplateLibraryScreenState();
}

class _TemplateLibraryScreenState extends State<TemplateLibraryScreen> {
  static const List<String> _categories = [
    'All',
    'Kertas Kerja',
    'Memo',
    'Treasury',
  ];

  static const TemplateList _starterTemplates = [
    {
      'title': 'Kertas Kerja Program',
      'category': 'Kertas Kerja',
      'version': 'v3.2',
      'format': 'DOCX',
    },
    {
      'title': 'Official Memo',
      'category': 'Memo',
      'version': 'v2.1',
      'format': 'DOCX',
    },
    {
      'title': 'Treasury Budget Form',
      'category': 'Treasury',
      'version': 'v1.4',
      'format': 'XLSX',
    },
  ];

  late final TemplateLibraryService _service;
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  bool _fromCache = false;
  DateTime? _cachedAt;
  String? _errorMessage;
  TemplateList _templates = _starterTemplates;
  String _selectedCategory = 'All';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? TemplateLibraryService();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
    _fetchTemplates(forceRefresh: false);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchTemplates({required bool forceRefresh}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final TemplateLibraryResult result = forceRefresh
        ? await _service.retryFetch()
        : await _service.loadTemplates(forceRefresh: false);

    if (!mounted) return;

    final hasRemoteTemplates = result.templates.isNotEmpty;
    setState(() {
      _templates = hasRemoteTemplates ? result.templates : _starterTemplates;
      _fromCache = hasRemoteTemplates && result.fromCache;
      _cachedAt = hasRemoteTemplates ? result.cachedAt : null;
      _errorMessage = hasRemoteTemplates ? result.errorMessage : null;
      _isLoading = false;
    });
  }

  TemplateList get _filteredTemplates {
    return _templates.where((TemplateMap item) {
      final title = (item['title'] ?? item['name'] ?? '').toString();
      final category = (item['category'] ?? item['type'] ?? '').toString();
      final version = (item['version'] ?? '').toString();

      final matchesCategory = _selectedCategory == 'All' ||
          category.toLowerCase().contains(_selectedCategory.toLowerCase()) ||
          title.toLowerCase().contains(_selectedCategory.toLowerCase());

      final matchesQuery = _searchQuery.isEmpty ||
          title.toLowerCase().contains(_searchQuery) ||
          category.toLowerCase().contains(_searchQuery) ||
          version.toLowerCase().contains(_searchQuery);

      return matchesCategory && matchesQuery;
    }).toList();
  }

  String _formatTimestamp(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month/${dt.year} $hour:$minute';
  }

  void _showActionSnack(String label, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label: $title')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleTemplates = _filteredTemplates;
    final showOfflineCard =
        !_isLoading && _errorMessage != null && _templates.isEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FA),
      body: RefreshIndicator(
        onRefresh: () => _fetchTemplates(forceRefresh: true),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Teal Figma header block
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.of(context).padding.top + 14,
                20,
                20,
              ),
              decoration: const BoxDecoration(
                color: SatsColors.primaryAccent,
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'SATS',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        'JPK SAKURA',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Template Library',
                    style: TextStyle(
                      color: SatsColors.darkInk,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Official forms, always the latest version',
                    style: TextStyle(
                      color: Color(0xFF134E57),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Search field
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search templates',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: SatsColors.borderGrey),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide:
                            const BorderSide(color: SatsColors.borderGrey),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Category filter chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _categories.map((category) {
                        final selected = _selectedCategory == category;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: selected,
                            selectedColor: SatsColors.primaryAccent,
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : SatsColors.darkInk,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                            side: BorderSide(
                              color: selected
                                  ? SatsColors.primaryAccent
                                  : SatsColors.borderGrey,
                            ),
                            onSelected: (_) {
                              setState(() => _selectedCategory = category);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  if (_fromCache && _cachedAt != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F7FA),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Saved cache (${_formatTimestamp(_cachedAt!)}) — pull down to refresh',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: SatsColors.darkInk,
                        ),
                      ),
                    ),
                  ],

                  if (_errorMessage != null && _templates.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFBEAEA),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: SatsColors.errorRed,
                              ),
                            ),
                          ),
                          TextButton(
                            key: const Key('retry_templates_banner_btn'),
                            onPressed: () => _fetchTemplates(forceRefresh: true),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 14),

                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 56),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (showOfflineCard)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 36,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: SatsColors.borderGrey),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.power_off_rounded,
                            size: 72,
                            color: Color(0xFFE5735A),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Connection lost...',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: SatsColors.darkInk,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _errorMessage ??
                                'Looks like you have no internet connection.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              key: const Key('retry_templates_btn'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: SatsColors.primaryAccent,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () =>
                                  _fetchTemplates(forceRefresh: true),
                              child: const Text('Retry'),
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (visibleTemplates.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: SatsColors.borderGrey),
                      ),
                      child: const Text(
                        'No matching templates found.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: SatsColors.darkInk,
                        ),
                      ),
                    )
                  else
                    ...visibleTemplates.map((TemplateMap item) {
                      final title = (item['title'] ??
                              item['name'] ??
                              'Untitled Template')
                          .toString();
                      final version =
                          (item['version'] ?? 'v1.0').toString();
                      final format = (item['format'] ??
                              (title.toLowerCase().contains('budget')
                                  ? 'XLSX'
                                  : 'DOCX'))
                          .toString()
                          .toUpperCase();

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: SatsColors.borderGrey),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  children: [
                                    const Icon(
                                      Icons.description_outlined,
                                      size: 28,
                                      color: SatsColors.darkInk,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      format,
                                      style: const TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        color: SatsColors.darkInk,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: SatsColors.darkInk,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Version $version',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: SatsColors.primaryAccent,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                if (widget.onUseTemplate != null) {
                                  widget.onUseTemplate!(item);
                                } else {
                                  _showActionSnack('Opening template', title);
                                }
                              },
                              child: const Text(
                                'Use Template',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: SatsColors.darkInk,
                                side: const BorderSide(
                                  color: SatsColors.primaryAccent,
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: () {
                                if (widget.onUploadDraft != null) {
                                  widget.onUploadDraft!(item);
                                } else {
                                  _showActionSnack('Upload draft for', title);
                                }
                              },
                              child: const Text(
                                'Upload Draft',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}