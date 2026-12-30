import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sats_app/features/deadlines/models/deadline_model.dart';

/// Saves and loads FR-06 deadlines in the Firestore `deadlines` collection.
class DeadlineRepository {
  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('deadlines');

  /// Live list of deadlines, earliest due date first.
  Stream<List<SatsDeadlineItem>> watch() => _col
      .orderBy('dueDateTime')
      .snapshots()
      .map((snap) => snap.docs.map(_fromDoc).toList());

  /// Creates the deadline, or overwrites the one with the same id.
  Future<void> save(SatsDeadlineItem item) => _col.doc(item.id).set({
    'title': item.title,
    'programme': item.programme,
    'documentType': item.documentType,
    'responsible': item.responsible,
    'type': item.type.name,
    'dueDateTime': Timestamp.fromDate(item.dueDateTime),
    'reminderOffset': item.reminderOffset,
    'isCompleted': item.isCompleted,
    'isNudged': item.isNudged,
    'isEscalated': item.isEscalated,
  });

  SatsDeadlineItem _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return SatsDeadlineItem(
      id: doc.id,
      title: data['title'] as String,
      programme: data['programme'] as String,
      documentType: data['documentType'] as String,
      responsible: data['responsible'] as String,
      type: DeadlineType.values.byName(data['type'] as String),
      dueDateTime: (data['dueDateTime'] as Timestamp).toDate(),
      reminderOffset: data['reminderOffset'] as String,
      isCompleted: data['isCompleted'] as bool? ?? false,
      isNudged: data['isNudged'] as bool? ?? false,
      isEscalated: data['isEscalated'] as bool? ?? false,
    );
  }
}