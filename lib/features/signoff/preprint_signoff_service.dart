import 'package:cloud_firestore/cloud_firestore.dart';

typedef SignoffMap = Map<String, dynamic>;
typedef SignoffList = List<SignoffMap>;

class PreprintQueueSummary {
  final int queueTotal;
  final int awaitingPreApproval;
  final int readyToPrint;
  final int pendingReviews;
  final SignoffList items;

  const PreprintQueueSummary({
    required this.queueTotal,
    required this.awaitingPreApproval,
    required this.readyToPrint,
    required this.pendingReviews,
    required this.items,
  });

  factory PreprintQueueSummary.fromItems(SignoffList items) {
    int awaiting = 0;
    int ready = 0;
    int pending = 0;

    for (final item in items) {
      final status = (item['status'] ?? '').toString().toUpperCase();
      final stage = (item['approvalStage'] ?? '').toString();

      if (status.contains('APPROV') ||
          status.contains('READY') ||
          stage.contains('3/3')) {
        ready++;
      } else if (stage.contains('2/3') ||
          status.contains('AWAITING') ||
          status.contains('PRE-APPROV')) {
        awaiting++;
      } else {
        pending++;
      }
    }

    return PreprintQueueSummary(
      queueTotal: items.length,
      awaitingPreApproval: awaiting,
      readyToPrint: ready,
      pendingReviews: pending,
      items: items,
    );
  }
}

class PreprintSignoffService {
  final FirebaseFirestore _firestore;

  PreprintSignoffService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<PreprintQueueSummary> watchQueue() {
    return _firestore.collection('submissions').snapshots().map((snapshot) {
      final items = snapshot.docs.map((doc) {
        final data = doc.data();
        return SignoffMap.from({
          'id': doc.id,
          ...data,
        });
      }).toList();

      return PreprintQueueSummary.fromItems(items);
    });
  }

  SignoffList filterItems(SignoffList items, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return items;

    return items.where((item) {
      final title = (item['title'] ?? item['name'] ?? '').toString().toLowerCase();
      final fileName = (item['fileName'] ?? '').toString().toLowerCase();
      final status = (item['status'] ?? '').toString().toLowerCase();
      return title.contains(q) || fileName.contains(q) || status.contains(q);
    }).toList();
  }

  Future<void> confirmPreprintSignoff({
    required String documentId,
    required String presidentName,
  }) async {
    await _firestore.collection('submissions').doc(documentId).update({
      'status': 'APPROVED',
      'approvalStage': '3/3',
      'preprintSignedOff': true,
      'signedOffBy': presidentName,
      'signedOffAt': FieldValue.serverTimestamp(),
    });
  }
}