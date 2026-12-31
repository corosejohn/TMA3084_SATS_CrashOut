import 'package:flutter_test/flutter_test.dart';
import 'package:sats_app/features/treasury/models/treasury_record_model.dart';

void main() {
  TreasuryRecord record(int pages) => TreasuryRecord(
    id: '1',
    programme: 'P',
    fileName: 'a.pdf',
    displayTitle: 'a',
    fileSizeLabel: '640 KB',
    pageCount: pages,
    format: TreasuryFileFormat.pdf,
    verifiedBy: 'Treasurer',
    totalAmount: 'RM 1.00',
    dateLabel: '01 Jan 2027',
  );

  test('page label is singular or plural', () {
    expect(record(1).sizeAndPagesLabel, '640 KB • 1 page');
    expect(record(4).sizeAndPagesLabel, '640 KB • 4 pages');
  });

  test('xlsx has a short badge', () {
    expect(TreasuryFileFormat.xlsx.shortBadge, 'XLS');
  });
}