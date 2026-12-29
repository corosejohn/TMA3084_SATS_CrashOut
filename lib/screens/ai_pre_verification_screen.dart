import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:sats_app/services/ai_verification_service.dart';

enum AiVerificationState {
  success,
  unavailable,
  issuesFound,
}

class AiIssueItem {
  final String title;
  final String detail;
  final String action;

  const AiIssueItem({
    required this.title,
    required this.detail,
    required this.action,
  });
}

class AiPreVerificationScreen extends StatefulWidget {
  final AiVerificationState initialState;
  final String documentTitle;
  final String submittedAt;
  final String authorLabel;
  final String statusBadge;
  final AiVerificationService? verificationService;
  final VoidCallback? onSubmitDocument;
  final VoidCallback? onViewHistory;

  const AiPreVerificationScreen({
    super.key,
    this.initialState = AiVerificationState.success,
    this.documentTitle = 'Proposal_Sakura_Showcase_2026.pdf',
    this.submittedAt = 'Submitted: 14/10/2026 10:30 AM',
    this.authorLabel = 'Author: Nur Aisyah (Secretary)',
    this.statusBadge = 'DRAFT',
    this.verificationService,
    this.onSubmitDocument,
    this.onViewHistory,
  });

  @override
  State<AiPreVerificationScreen> createState() =>
      _AiPreVerificationScreenState();
}

class _AiPreVerificationScreenState extends State<AiPreVerificationScreen> {
  // SATS Palette
  static const Color _bgColor = Color(0xFFFCFBFB);
  static const Color _primaryColor = Color(0xFF0BB0CF);
  static const Color _darkText = Color(0xFF3E2F59);
  static const Color _mutedText = Color(0xFF6B6578);
  static const Color _successCardBg = Color(0xFFEAFFEB);
  static const Color _successGreen = Color(0xFF3B6E22);
  static const Color _errorCardBg = Color(0xFFFFD5D2);
  static const Color _errorRed = Color(0xFFE53924);
  static const Color _badgeBg = Color(0xFFE3F5F9);

  late final AiVerificationService _verificationService;
  late AiVerificationState _currentState;
  AiVerificationResult? _latestResult;
  PlatformFile? _selectedFile;
  bool _isScanning = false;
  String? _documentTitle;
  String? _submittedAt;

  final List<AiIssueItem> _demoIssues = const [
    AiIssueItem(
      title: 'Calculation Error found',
      detail: 'Sum mismatch in Sakura Showcase 2026',
      action: 'Recalculate and update total to RM 1,400.00',
    ),
    AiIssueItem(
      title: 'Missing Information',
      detail: 'Approving signature line and missing No.Jilid',
      action: 'Insert JPK signature and attach No.Jilid',
    ),
    AiIssueItem(
      title: 'Calculation Error found',
      detail: 'Date format inconsistent',
      action: 'Standardise all dates to (DD/MM/YYYY) format',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _verificationService =
        widget.verificationService ?? LocalDocumentVerificationService();
    _currentState = widget.initialState;
    _documentTitle = widget.documentTitle;
    _submittedAt = widget.submittedAt;
  }

  String _formatBytes(int? bytes) {
    if (bytes == null || bytes <= 0) return '0 B';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  AiVerificationState _mapStatusToState(AiCheckStatus status) {
    return switch (status) {
      AiCheckStatus.passed => AiVerificationState.success,
      AiCheckStatus.issuesFound => AiVerificationState.issuesFound,
      AiCheckStatus.unavailable => AiVerificationState.unavailable,
      AiCheckStatus.checking => _currentState,
      AiCheckStatus.idle => _currentState,
    };
  }

  List<AiIssueItem> get _activeIssues {
    final findings = _latestResult?.findings ?? const <AiFinding>[];
    if (findings.isEmpty) {
      return _demoIssues;
    }
    return findings
        .map(
          (f) => AiIssueItem(
            title: f.severity.toLowerCase() == 'error'
                ? 'Verification Error'
                : 'Verification Warning',
            detail: f.message,
            action: f.location != null
                ? 'Review section: ${f.location}'
                : 'Update the document and re-run AI Check.',
          ),
        )
        .toList();
  }

  Future<void> _pickAndVerifyDocument() async {
    setState(() => _isScanning = true);
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'doc', 'docx', 'png', 'jpg', 'jpeg'],      );

      if (picked.isEmpty) {
        if (!mounted) return;
        setState(() => _isScanning = false);
        return;
      }

      final file = picked.first;
      final sizeBytes = file.lengthSync() ?? await file.length();
      final now = DateTime.now();
      final formattedTime =
          '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year} '
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      if (!mounted) return;
      setState(() {
        _selectedFile = file;
        _documentTitle = '${file.name} (${_formatBytes(sizeBytes)})';
        _submittedAt = 'Selected: $formattedTime';
      });

      final result = await _verificationService.verifyDocument(file);
      if (!mounted) return;

      setState(() {
        _latestResult = result;
        _currentState = _mapStatusToState(result.status);
        _isScanning = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isScanning = false;
        _currentState = AiVerificationState.unavailable;
        _latestResult = AiVerificationResult(
          status: AiCheckStatus.unavailable,
          fileName: _selectedFile?.name ?? widget.documentTitle,
          reason: 'Unable to pick or verify file: $e',
        );
      });
    }
  }

  Future<void> _runAiCheck() async {
    if (_selectedFile != null) {
      setState(() => _isScanning = true);
      try {
        final result = await _verificationService.verifyDocument(_selectedFile!);
        if (!mounted) return;
        setState(() {
          _latestResult = result;
          _currentState = _mapStatusToState(result.status);
          _isScanning = false;
        });
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _isScanning = false;
          _currentState = AiVerificationState.unavailable;
          _latestResult = AiVerificationResult(
            status: AiCheckStatus.unavailable,
            fileName: _selectedFile?.name ?? widget.documentTitle,
            reason: 'Verification failed: $e',
          );
        });
      }
      return;
    }

    await _pickAndVerifyDocument();
  }

  void _handleSubmitOrContinue() {
    if (widget.onSubmitDocument != null) {
      widget.onSubmitDocument!();
      return;
    }

    final message = _currentState == AiVerificationState.unavailable
        ? 'Continuing manually - draft remains unchanged.'
        : 'Document submitted for review.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _handleSecondaryFooterTap() {
    if (widget.onViewHistory != null &&
        _currentState == AiVerificationState.success) {
      widget.onViewHistory!();
      return;
    }
    if (_currentState == AiVerificationState.unavailable) {
      Navigator.maybePop(context);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening AI Check History...')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AI Pre-Verification',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _darkText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Google Gemini API',
                      style: TextStyle(
                        fontSize: 12,
                        color: _mutedText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildDocumentInfoCard(),
                    const SizedBox(height: 16),
                    _isScanning ? _buildScanningCard() : _buildResultCard(),
                    const SizedBox(height: 14),
                    _buildDisclaimerCard(),
                    const SizedBox(height: 14),
                    _buildActionButtons(),
                    if (_currentState != AiVerificationState.issuesFound) ...[
                      const SizedBox(height: 10),
                      _buildFooterLink(),
                    ],
                  ],
                ),
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'SATS / JPK SAKURA',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: _darkText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              InkWell(
                onTap: () => Navigator.maybePop(context),
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  child: Row(
                    children: [
                      Icon(Icons.arrow_back, color: Colors.black87, size: 22),
                      SizedBox(width: 8),
                      Text(
                        'Home',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _darkText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 7),
                decoration: BoxDecoration(
                  color: _primaryColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'SATS',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDocumentInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _documentTitle ?? widget.documentTitle,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _submittedAt ?? widget.submittedAt,
            style: const TextStyle(
              fontSize: 12,
              color: _mutedText,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.authorLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    color: _mutedText,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                decoration: BoxDecoration(
                  color: _badgeBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  widget.statusBadge,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScanningCard() {
    return Container(
      width: double.infinity,
      height: 250,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: _primaryColor),
          SizedBox(height: 16),
          Text(
            'Scanning document with Gemini AI...',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _darkText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard() {
    return switch (_currentState) {
      AiVerificationState.success => _buildNoIssuesCard(),
      AiVerificationState.unavailable => _buildUnavailableCard(),
      AiVerificationState.issuesFound => _buildIssuesFoundCard(),
    };
  }

  Widget _buildNoIssuesCard() {
    final bullets = [
      _latestResult?.reason ??
          'Budget & Calculation: 100% accurate (No math errors found)',
      'Missing Fields: All required sections and signatories complete',
      'Formatting & Guidelines: Complies with College Sakura standards',
      'Memos: Clear and Properly Indexed',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        color: _successCardBg,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(
            Icons.verified,
            size: 74,
            color: _successGreen,
          ),
          const SizedBox(height: 8),
          const Text(
            'No Issues Found',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Gemini AI has scanned your document and found 0 errors',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 14),
          ...bullets.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '* ',
                    style: TextStyle(fontSize: 12, color: _darkText),
                  ),
                  Expanded(
                    child: Text(
                      text,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.35,
                        color: _darkText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnavailableCard() {
    final bullets = [
      _latestResult?.reason ??
          'Status: No internet connection or AI service timeout',
      'Draft State: Unchanged until manual action or retry',
      'Next Step: Tap Retry or continue editing manually',
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      decoration: BoxDecoration(
        color: _errorCardBg,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(
            Icons.warning_rounded,
            size: 74,
            color: _errorRed,
          ),
          const SizedBox(height: 8),
          const Text(
            'AI Pre-Verification Unavailable',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'AI service unavailable or network failed. Unable to complete scan draft remains unchanged',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 1.35,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 16),
          ...bullets.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '* ',
                    style: TextStyle(fontSize: 12, color: _darkText),
                  ),
                  Expanded(
                    child: Text(
                      text,
                      style: const TextStyle(
                        fontSize: 11.5,
                        height: 1.35,
                        color: _darkText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIssuesFoundCard() {
    final items = _activeIssues;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
      decoration: BoxDecoration(
        color: _errorCardBg,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(items.length, (index) {
          final item = items[index];
          return Padding(
            padding: EdgeInsets.only(
              bottom: index == items.length - 1 ? 0 : 18,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _darkText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.detail,
                  style: const TextStyle(
                    fontSize: 12,
                    color: _mutedText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.action,
                  style: const TextStyle(
                    fontSize: 12,
                    color: _mutedText,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildDisclaimerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'AI Accuracy Disclaimer',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: _darkText,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'AI results may be inaccurate. Please review the proposal and budget manually before final submission.',
            style: TextStyle(
              fontSize: 11.5,
              height: 1.35,
              color: _mutedText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    final primaryLabel = _selectedFile == null
        ? 'Pick & Run AI Check'
        : 'Re-run AI Check';

    final secondaryLabel = _currentState == AiVerificationState.unavailable
        ? 'Continue Manually'
        : 'Submit Document';

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 46,
          child: ElevatedButton.icon(
            onPressed: _isScanning ? null : _pickAndVerifyDocument,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.folder_open, size: 20),
            label: Text(
              primaryLabel,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        if (_selectedFile != null) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: _isScanning ? null : _runAiCheck,
              style: OutlinedButton.styleFrom(
                foregroundColor: _darkText,
                side: const BorderSide(color: _primaryColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.auto_awesome, size: 19),
              label: const Text(
                'Verify Current File Again',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: ElevatedButton.icon(
            onPressed: _isScanning ? null : _handleSubmitOrContinue,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: _currentState == AiVerificationState.unavailable
                ? const SizedBox.shrink()
                : const Icon(Icons.upload_file, size: 20),
            label: Text(
              secondaryLabel,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooterLink() {
    final isUnavailable = _currentState == AiVerificationState.unavailable;
    return Center(
      child: TextButton.icon(
        onPressed: _handleSecondaryFooterTap,
        icon: Icon(
          isUnavailable ? Icons.refresh : Icons.history,
          size: 18,
          color: _mutedText,
        ),
        label: Text(
          isUnavailable
              ? 'Keep Draft Unchanged & Return'
              : 'View Check History',
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: _darkText,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 3,
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: _primaryColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Icon(Icons.auto_awesome_outlined, color: _darkText, size: 22),
          const SizedBox(height: 2),
          const Text(
            'AI Check',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: _darkText,
            ),
          ),
        ],
      ),
    );
  }
}


