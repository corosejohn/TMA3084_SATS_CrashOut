import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sats_app/features/booking/models/signing_slot_model.dart';

class SlotAlreadyBookedException implements Exception {}

/// Saves and loads FR-08 bookings in the Firestore `appointments` collection.
class BookingRepository {
  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('appointments');

  /// One document per signer, day and time, so a slot can only exist once.
  static String slotId(SignerRole signer, DateTime date, String timeSlot) =>
      '${signer.name}_${date.year}-${date.month}-${date.day}_$timeSlot';

  Stream<List<SigningAppointment>> watch() =>
      _col.snapshots().map((snap) => snap.docs.map(_fromDoc).toList());

  /// Books the slot in a transaction. Only the first booking succeeds.
  Future<void> book(SigningAppointment a) {
    final ref = _col.doc(a.id);
    return FirebaseFirestore.instance.runTransaction((tx) async {
      final existing = await tx.get(ref);
      if (existing.exists) throw SlotAlreadyBookedException();
      tx.set(ref, {
        'signer': a.signer.name,
        'purpose': a.purpose,
        'programme': a.programme,
        'noJilid': a.noJilid,
        'date': Timestamp.fromDate(a.date),
        'timeSlot': a.timeSlot,
      });
    });
  }

  Future<void> cancel(String id) => _col.doc(id).delete();

  SigningAppointment _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return SigningAppointment(
      id: doc.id,
      signer: SignerRole.values.byName(data['signer'] as String),
      purpose: data['purpose'] as String,
      programme: data['programme'] as String,
      noJilid: data['noJilid'] as String,
      date: (data['date'] as Timestamp).toDate(),
      timeSlot: data['timeSlot'] as String,
    );
  }
}