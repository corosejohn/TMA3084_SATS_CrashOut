import 'package:cloud_firestore/cloud_firestore.dart';

typedef SubmissionMap = Map<String, dynamic>;
typedef SubmissionList = List<SubmissionMap>;

class StatusDashboardSummary {
  final int totalSubmissions;
  final int paperworkCount;
  final int memoCount;
  final int treasuryCount;
  final SubmissionList items;

  const StatusDashboardSummary({
    required this.totalSubmissions,
    required this.paperworkCount,
    required this.memoCount,
    required this.treasuryCount,
    required this.items,
  });

  factory StatusDashboardSummary.fromItems(SubmissionList items) {
    int paperwork = 0;
    int memo = 0;
    int treasury = 0;

    for (final item in items) {
      final rawType =
          (item['type'] ?? item['category'] ?? item['docType'] ?? '')
              .toString()
              .toLowerCase();

      if (rawType.contains('memo')) {
        memo++;
      } else if (rawType.contains('treasury') || rawType.contains('budget')) {
        treasury++;
      } else {
        paperwork++;
      }
    }

    return StatusDashboardSummary(
      totalSubmissions: items.length,
      paperworkCount: paperwork,
      memoCount: memo,
      treasuryCount: treasury,
      items: items,
    );
  }
}

class StatusDashboardService {
  final FirebaseFirestore _firestore;

  StatusDashboardService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<StatusDashboardSummary> watchSubmissions() {
    return _firestore.collection('submissions').snapshots().map((snapshot) {
      final items = snapshot.docs.map((doc) {
        final data = doc.data();
        return SubmissionMap.from({
          'id': doc.id,
          ...data,
        });
      }).toList();

      return StatusDashboardSummary.fromItems(items);
    });
  }

  SubmissionList filterByCategory(
    SubmissionList items,
    String categoryFilter,
  ) {
    if (categoryFilter == 'All') return items;

    final target = categoryFilter.toLowerCase();
    return items.where((item) {
      final rawType =
          (item['type'] ?? item['category'] ?? item['docType'] ?? '')
              .toString()
              .toLowerCase();
      final title = (item['title'] ?? '').toString().toLowerCase();

      if (target.contains('paperwork') || target.contains('kertas')) {
        return rawType.contains('paperwork') ||
            rawType.contains('kertas') ||
            title.contains('kertas kerja');
      }
      if (target.contains('memo')) {
        return rawType.contains('memo') || title.contains('memo');
      }
      if (target.contains('treasury')) {
        return rawType.contains('treasury') ||
            rawType.contains('budget') ||
            title.contains('treasury');
      }
      return true;
    }).toList();
  }
}