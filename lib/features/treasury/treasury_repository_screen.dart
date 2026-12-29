import 'package:flutter/material.dart';
import 'package:sats_app/core/theme/app_theme.dart';
import 'package:sats_app/features/treasury/models/treasury_record_model.dart';

/// FR-07-01: Treasury Repository & Receipt Upload Screen
class TreasuryRepositoryScreen extends StatefulWidget {
  final bool canView;
  final bool canUpload;
  final List<TreasuryRecord>? initialRecords;

  const TreasuryRepositoryScreen({
    super.key,
    this.canView = true,
    this.canUpload = true,
    this.initialRecords,
  });

  @override
  State<TreasuryRepositoryScreen> createState() =>
      _TreasuryRepositoryScreenState();
}

class _TreasuryRepositoryScreenState extends State<TreasuryRepositoryScreen> {
  final List<String> _programmes = const [
    'Sakura Show Case 2026',
    'Sakura Kenyalang 2026',
    'AGM JPK Sakura',
    'Anggaran Majlis Makan Malam',
  ];

  late String _selectedProgramme;
  late List<TreasuryRecord> _records;
  TreasuryRecord? _stagedUpload;

  @override
  void initState() {
    super.initState();
    _selectedProgramme = _programmes.first;
    _records =
        widget.initialRecords ??
        [
          const TreasuryRecord(
            id: 'TR-001',
            programme: 'Sakura Show Case 2026',
            fileName: 'Sakura_Receipts_Dec.pdf',
            displayTitle: 'Sakura Showcase 2026 - Financial Report.pdf',
            fileSizeLabel: '640 KB',
            pageCount: 4,
            format: TreasuryFileFormat.pdf,
            verifiedBy: 'Treasurer',
            totalAmount: 'RM 3,450.00',
            dateLabel: '12 Nov 2026',
            auditHighlights: [
              'Official Venue & PA System Deposit â€” RM 1,500.00',
              'Stage Backdrop & Printing Vouchers â€” RM 1,150.00',
              'Committee Refreshments & Logistics â€” RM 800.00',
            ],
          ),
          const TreasuryRecord(
            id: 'TR-002',
            programme: 'Sakura Show Case 2026',
            fileName: 'Financial_Report_v2.xlsx',
            displayTitle: 'Financial_Report_v2.xlsx',
            fileSizeLabel: '320 KB',
            pageCount: 2,
            format: TreasuryFileFormat.xlsx,
            verifiedBy: 'Treasurer',
            totalAmount: 'RM 3,450.00',
            dateLabel: '14 Nov 2026',
            auditHighlights: [
              'Income vs Expenditure Reconciliation Sheet Verified',
              'Zero variance against approved HEP budget allocation',
            ],
          ),
          const TreasuryRecord(
            id: 'TR-003',
            programme: 'Sakura Kenyalang 2026',
            fileName: 'Kenyalang_Audit_Receipts.pdf',
            displayTitle: 'Sakura Kenyalang 2026 - Audit Receipts.pdf',
            fileSizeLabel: '1.4 MB',
            pageCount: 6,
            format: TreasuryFileFormat.pdf,
            verifiedBy: 'Treasurer',
            totalAmount: 'RM 2,180.00',
            dateLabel: '08 Nov 2026',
            auditHighlights: [
              'Cultural Attire Rental & Transport Receipts â€” RM 1,400.00',
              'Hospitality & Souvenir Vouchers â€” RM 780.00',
            ],
          ),
        ];
  }

  List<TreasuryRecord> get _visibleRecords {
    final matching = _records
        .where((r) => r.programme == _selectedProgramme)
        .toList();
    return matching.isEmpty ? _records : matching;
  }

  void _openFilePickerSheet() {
    final sampleCandidates = [
      TreasuryRecord(
        id: 'STAGED-1',
        programme: _selectedProgramme,
        fileName: 'Venue_Deposit_Receipt.pdf',
        displayTitle: '$_selectedProgramme - Venue Receipt.pdf',
        fileSizeLabel: '480 KB',
        pageCount: 2,
        format: TreasuryFileFormat.pdf,
        verifiedBy: 'Treasurer',
        totalAmount: 'RM 1,250.00',
        dateLabel: '06 Dec 2026',
        auditHighlights: const [
          'Official Dewan Arena Gemilang Deposit Receipt â€” RM 1,250.00',
        ],
      ),
      TreasuryRecord(
        id: 'STAGED-2',
        programme: _selectedProgramme,
        fileName: 'Budget_Ledger_Final.xlsx',
        displayTitle: 'Budget_Ledger_Final.xlsx',
        fileSizeLabel: '290 KB',
        pageCount: 3,
        format: TreasuryFileFormat.xlsx,
        verifiedBy: 'Treasurer',
        totalAmount: 'RM 4,120.00',
        dateLabel: '06 Dec 2026',
        auditHighlights: const [
          'Finalized Programme Ledger & Petty Cash Breakdown',
        ],
      ),
      TreasuryRecord(
        id: 'STAGED-3',
        programme: _selectedProgramme,
        fileName: 'Catering_Invoice_Scan.jpg',
        displayTitle: 'Catering_Invoice_Scan.jpg',
        fileSizeLabel: '1.8 MB',
        pageCount: 1,
        format: TreasuryFileFormat.jpg,
        verifiedBy: 'Treasurer',
        totalAmount: 'RM 960.00',
        dateLabel: '06 Dec 2026',
        auditHighlights: const ['Signed Catering Tax Invoice #INV-2026-884'],
      ),
    ];

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Receipt or Financial Report',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: SatsColors.darkInk,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Allowed: PDF, XLSX, JPG, PNG (Max 10MB)',
                style: TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: 14),
              ...sampleCandidates.map(
                (candidate) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: _FormatIconBadge(format: candidate.format),
                  title: Text(
                    candidate.fileName,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: SatsColors.darkInk,
                    ),
                  ),
                  subtitle: Text(
                    '${candidate.fileSizeLabel} â€¢ ${candidate.totalAmount}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  trailing: const Icon(
                    Icons.add_circle_outline,
                    color: SatsColors.primaryAccent,
                  ),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() => _stagedUpload = candidate);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmUpload() {
    if (_stagedUpload == null) {
      _openFilePickerSheet();
      return;
    }

    final confirmed = TreasuryRecord(
      id: 'TR-00${_records.length + 1}',
      programme: _selectedProgramme,
      fileName: _stagedUpload!.fileName,
      displayTitle: _stagedUpload!.displayTitle,
      fileSizeLabel: _stagedUpload!.fileSizeLabel,
      pageCount: _stagedUpload!.pageCount,
      format: _stagedUpload!.format,
      verifiedBy: _stagedUpload!.verifiedBy,
      totalAmount: _stagedUpload!.totalAmount,
      dateLabel: _stagedUpload!.dateLabel,
      auditHighlights: _stagedUpload!.auditHighlights,
    );

    setState(() {
      _records.insert(0, confirmed);
      _stagedUpload = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${confirmed.fileName} uploaded to Treasury Repository.'),
      ),
    );
  }

  void _openReceiptViewer(TreasuryRecord record) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ReceiptViewerScreen(record: record)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.canView) {
      return Scaffold(
        appBar: const SatsModuleAppBar(title: 'Treasury Repository'),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: SatsColors.borderGrey),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 40,
                    color: SatsColors.errorRed,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'ACCESS RESTRICTED',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: SatsColors.darkInk,
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Authorized Treasurer & President Only. Contact JPK Treasurer for financial audit access.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: const SatsModuleAppBar(title: 'Treasury Repository'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // PROGRAMME Label & Dropdown
          const Text(
            'PROGRAMME',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: SatsColors.borderGrey),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedProgramme,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down),
                style: const TextStyle(
                  fontSize: 13,
                  color: SatsColors.darkInk,
                  fontWeight: FontWeight.w500,
                ),
                items: _programmes
                    .map(
                      (prog) => DropdownMenuItem<String>(
                        value: prog,
                        child: Text(prog),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedProgramme = val);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Dashed Cyan Upload Dropzone (Visible for Treasurer)
          if (widget.canUpload) ...[
            GestureDetector(
              key: const Key('treasury_upload_dropzone'),
              onTap: _openFilePickerSheet,
              child: CustomPaint(
                painter: _DashedRoundedRectPainter(
                  color: SatsColors.primaryAccent,
                  strokeWidth: 1.6,
                  borderRadius: 16,
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 28,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    color: _stagedUpload != null
                        ? const Color(0xFFF0FBFD)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: _stagedUpload == null
                      ? const Column(
                          children: [
                            Icon(
                              Icons.cloud_upload_rounded,
                              size: 46,
                              color: SatsColors.primaryAccent,
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Tap to Upload Receipt or\nFinancial Report',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: SatsColors.darkInk,
                                height: 1.3,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Supported formats: PDF, XLSX,\nJPG, PNG ( Max 10MB)',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                                height: 1.3,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            const Icon(
                              Icons.check_circle,
                              size: 38,
                              color: SatsColors.primaryAccent,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _stagedUpload!.fileName,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: SatsColors.darkInk,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${_stagedUpload!.fileSizeLabel} â€¢ Ready to upload (tap to change)',
                              style: const TextStyle(
                                fontSize: 11,
                                color: SatsColors.primaryAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Treasury Repository File List Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: SatsColors.borderGrey),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Treasury Repository',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: SatsColors.darkInk,
                      ),
                    ),
                    Text(
                      '${_visibleRecords.length} files',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...List.generate(_visibleRecords.length, (index) {
                  final record = _visibleRecords[index];
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index == _visibleRecords.length - 1 ? 0 : 12,
                    ),
                    child: InkWell(
                      key: Key('treasury_record_${record.id}'),
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => _openReceiptViewer(record),
                      child: Row(
                        children: [
                          _FormatIconBadge(format: record.format),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  record.fileName,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: SatsColors.darkInk,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  record.fileSizeLabel,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            size: 18,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          if (widget.canUpload) ...[
            const SizedBox(height: 24),
            Center(
              child: SizedBox(
                width: 240,
                child: ElevatedButton(
                  key: const Key('confirm_treasury_upload_btn'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: SatsColors.primaryAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  onPressed: _confirmUpload,
                  child: const Text(
                    'Confirm Upload',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// FR-07-02: Receipt & Financial Report Viewer Screen
class ReceiptViewerScreen extends StatefulWidget {
  final TreasuryRecord record;

  const ReceiptViewerScreen({super.key, required this.record});

  @override
  State<ReceiptViewerScreen> createState() => _ReceiptViewerScreenState();
}

class _ReceiptViewerScreenState extends State<ReceiptViewerScreen> {
  bool _showAuditPreview = false;

  @override
  Widget build(BuildContext context) {
    final record = widget.record;

    return Scaffold(
      appBar: const SatsModuleAppBar(title: 'Treasury Repository'),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Audit Summary Card (Matches FR-07-02)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: SatsColors.borderGrey),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x0A000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 48,
                            decoration: BoxDecoration(
                              color: SatsColors.darkInk,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                record.format.shortBadge,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: SatsColors.darkInk,
                                  height: 1.3,
                                ),
                                children: [
                                  TextSpan(text: '${record.displayTitle}   '),
                                  TextSpan(
                                    text: record.sizeAndPagesLabel,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 22),
                      _AuditMetaRow(
                        label: 'Verified by',
                        value: record.verifiedBy,
                      ),
                      const Divider(height: 16),
                      _AuditMetaRow(
                        label: 'Total Amount',
                        value: record.totalAmount,
                      ),
                      const Divider(height: 16),
                      _AuditMetaRow(label: 'Date', value: record.dateLabel),
                    ],
                  ),
                ),

                if (_showAuditPreview) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: SatsColors.primaryAccent),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'VERIFIED DOCUMENT BREAKDOWN',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: SatsColors.primaryAccent,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEF9D6),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                'â€¢ Audited',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF689F38),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ...record.auditHighlights.map(
                          (line) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'â€¢ ',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: SatsColors.darkInk,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    line,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: SatsColors.darkInk,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Bottom-Right "Download / View PDF" Pill Button (Matches FR-07-02)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                key: const Key('download_view_pdf_btn'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SatsColors.primaryAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: () {
                  setState(() => _showAuditPreview = !_showAuditPreview);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        _showAuditPreview
                            ? 'Opened ${record.fileName} audit preview.'
                            : 'Closed document preview.',
                      ),
                    ),
                  );
                },
                child: Text(
                  _showAuditPreview
                      ? 'Hide ${record.format.extensionLabel} Preview'
                      : 'Download / View ${record.format.extensionLabel}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormatIconBadge extends StatelessWidget {
  final TreasuryFileFormat format;

  const _FormatIconBadge({required this.format});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 32,
      decoration: BoxDecoration(
        color: const Color(0xFF5A5D68),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        child: Text(
          format.shortBadge,
          style: const TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

class _AuditMetaRow extends StatelessWidget {
  final String label;
  final String value;

  const _AuditMetaRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: SatsColors.darkInk,
          ),
        ),
      ],
    );
  }
}

class _DashedRoundedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double borderRadius;

  const _DashedRoundedRectPainter({
    required this.color,
    required this.strokeWidth,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(borderRadius),
    );

    final path = Path()..addRRect(rrect);
    const dashWidth = 6.0;
    const dashSpace = 4.0;

    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0.0, metric.length)),
          paint,
        );
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundedRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.borderRadius != borderRadius;
  }
}

