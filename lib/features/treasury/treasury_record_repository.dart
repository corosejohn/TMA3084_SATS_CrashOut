import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sats_app/features/treasury/models/treasury_record_model.dart';

/// Saves and loads FR-07 record details in `treasuryRecords`.
/// Only metadata is stored. Files are not uploaded (needs Firebase Storage).
class TreasuryRecordRepository {
  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('treasuryRecords');

  Stream<List<TreasuryRecord>> watch() => _col
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map(_fromDoc).toList());

  Future<void> save(TreasuryRecord r) => _col.doc(r.id).set({
    'programme': r.programme,
    'fileName': r.fileName,
    'displayTitle': r.displayTitle,
    'fileSizeLabel': r.fileSizeLabel,
    'pageCount': r.pageCount,
    'format': r.format.name,
    'verifiedBy': r.verifiedBy,
    'totalAmount': r.totalAmount,
    'dateLabel': r.dateLabel,
    'auditHighlights': r.auditHighlights,
    'createdAt': Timestamp.now(),
  });

  TreasuryRecord _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return TreasuryRecord(
      id: doc.id,
      programme: data['programme'] as String,
      fileName: data['fileName'] as String,
      displayTitle: data['displayTitle'] as String,
      fileSizeLabel: data['fileSizeLabel'] as String,
      pageCount: data['pageCount'] as int,
      format: TreasuryFileFormat.values.byName(data['format'] as String),
      verifiedBy: data['verifiedBy'] as String,
      totalAmount: data['totalAmount'] as String,
      dateLabel: data['dateLabel'] as String,
      auditHighlights: List<String>.from(data['auditHighlights'] as List? ?? []),
    );
  }
}