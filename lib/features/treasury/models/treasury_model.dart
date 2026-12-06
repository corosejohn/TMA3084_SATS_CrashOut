enum TreasuryFileFormat { pdf, xlsx, jpg, png }

extension TreasuryFileFormatExtension on TreasuryFileFormat {
  String get extensionLabel {
    switch (this) {
      case TreasuryFileFormat.pdf:
        return 'PDF';
      case TreasuryFileFormat.xlsx:
        return 'XLSX';
      case TreasuryFileFormat.jpg:
        return 'JPG';
      case TreasuryFileFormat.png:
        return 'PNG';
    }
  }

  String get shortBadge {
    switch (this) {
      case TreasuryFileFormat.pdf:
        return 'PDF';
      case TreasuryFileFormat.xlsx:
        return 'XLS';
      case TreasuryFileFormat.jpg:
        return 'JPG';
      case TreasuryFileFormat.png:
        return 'PNG';
    }
  }
}

class TreasuryRecord {
  final String id;
  final String programme;
  final String fileName;
  final String displayTitle;
  final String fileSizeLabel;
  final int pageCount;
  final TreasuryFileFormat format;
  final String verifiedBy;
  final String totalAmount;
  final String dateLabel;
  final List<String> auditHighlights;

  const TreasuryRecord({
    required this.id,
    required this.programme,
    required this.fileName,
    required this.displayTitle,
    required this.fileSizeLabel,
    required this.pageCount,
    required this.format,
    required this.verifiedBy,
    required this.totalAmount,
    required this.dateLabel,
    this.auditHighlights = const [],
  });

  String get sizeAndPagesLabel => pageCount > 1
      ? '$fileSizeLabel • $pageCount pages'
      : '$fileSizeLabel • 1 page';
}
