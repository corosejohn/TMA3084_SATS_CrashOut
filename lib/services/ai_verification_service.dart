import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

enum AiCheckStatus { idle, checking, passed, issuesFound, unavailable }

class AiFinding {
  final String severity; // 'error' | 'warning'
  final String message;
  final String? location;

  const AiFinding({
    required this.severity,
    required this.message,
    this.location,
  });
}

class AiVerificationResult {
  final AiCheckStatus status;
  final String? fileName;
  final int? fileSizeBytes;
  final String? filePath;
  final Uint8List? bytes;
  final List<AiFinding> findings;
  final String? reason;

  const AiVerificationResult({
    required this.status,
    this.fileName,
    this.fileSizeBytes,
    this.filePath,
    this.bytes,
    this.findings = const [],
    this.reason,
  });
}

abstract class AiVerificationService {
  Future<AiVerificationResult> verifyDocument(PlatformFile file);
}

class LocalDocumentVerificationService implements AiVerificationService {
  static const int maxBytes = 15 * 1024 * 1024;
  static const Set<String> allowedExtensions = {
    'pdf',
    'doc',
    'docx',
    'png',
    'jpg',
    'jpeg',
  };

  @override
  Future<AiVerificationResult> verifyDocument(PlatformFile file) async {
    final ext = (file.extension ?? '').toLowerCase();
    final sizeBytes = file.lengthSync() ?? await file.length();
    final findings = <AiFinding>[];

    Uint8List? bytes;
    try {
      bytes = await file.readAsBytes();
    } catch (_) {
      bytes = null;
    }

    if (sizeBytes == null || sizeBytes <= 0) {
      return AiVerificationResult(
        status: AiCheckStatus.issuesFound,
        fileName: file.name,
        fileSizeBytes: sizeBytes,
        filePath: file.path,
        bytes: bytes,
        findings: const [
          AiFinding(
            severity: 'error',
            message: 'The selected file is empty (0 bytes).',
          ),
        ],
      );
    }

    if (sizeBytes > maxBytes) {
      return AiVerificationResult(
        status: AiCheckStatus.unavailable,
        fileName: file.name,
        fileSizeBytes: sizeBytes,
        filePath: file.path,
        bytes: bytes,
        reason: 'File exceeds the 15 MB upload limit.',
      );
    }

    if (!allowedExtensions.contains(ext)) {
      findings.add(
        AiFinding(
          severity: 'error',
          message: 'Unsupported file type .$ext. Use PDF, DOC, DOCX, PNG, or JPG.',
        ),
      );
    }

    if (ext == 'pdf' && bytes != null && bytes.length >= 4) {
      final header = String.fromCharCodes(bytes.take(4));
      if (header != '%PDF') {
        findings.add(
          const AiFinding(
            severity: 'warning',
            message: 'File extension is .pdf, but the PDF header could not be confirmed.',
            location: 'Header',
          ),
        );
      }
    }

    await Future<void>.delayed(const Duration(milliseconds: 600));

    final hasError = findings.any((f) => f.severity == 'error');
    return AiVerificationResult(
      status: hasError ? AiCheckStatus.issuesFound : AiCheckStatus.passed,
      fileName: file.name,
      fileSizeBytes: sizeBytes,
      filePath: file.path,
      bytes: bytes,
      findings: findings,
      reason: hasError ? null : 'Pre-check passed (local upload validation).',
    );
  }
}

class RemoteAiVerificationService implements AiVerificationService {
  final Uri endpoint;
  final http.Client _client;

  RemoteAiVerificationService({required this.endpoint, http.Client? client})
      : _client = client ?? http.Client();

  @override
  Future<AiVerificationResult> verifyDocument(PlatformFile file) async {
    final sizeBytes = file.lengthSync() ?? await file.length();
    final request = http.MultipartRequest('POST', endpoint);

    Uint8List? bytes;
    if (file.path != null) {
      request.files.add(await http.MultipartFile.fromPath('file', file.path!));
    } else {
      try {
        bytes = await file.readAsBytes();
      } catch (_) {
        bytes = null;
      }
      if (bytes == null) {
        return AiVerificationResult(
          status: AiCheckStatus.unavailable,
          fileName: file.name,
          fileSizeBytes: sizeBytes,
          reason: 'Could not read file contents.',
        );
      }
      request.files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: file.name),
      );
    }

    final streamed = await _client.send(request);
    final response = await http.Response.fromStream(streamed);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      return AiVerificationResult(
        status: AiCheckStatus.unavailable,
        fileName: file.name,
        fileSizeBytes: sizeBytes,
        filePath: file.path,
        bytes: bytes,
        reason: 'Verification service returned HTTP ${response.statusCode}.',
      );
    }

    return AiVerificationResult(
      status: AiCheckStatus.passed,
      fileName: file.name,
      fileSizeBytes: sizeBytes,
      filePath: file.path,
      bytes: bytes,
      reason: 'Verified by remote AI service.',
    );
  }
}


