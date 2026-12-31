import 'package:flutter_test/flutter_test.dart';
import 'package:sats_app/features/booking/booking_repository.dart';
import 'package:sats_app/features/booking/models/signing_slot_model.dart';

void main() {
  String id(SignerRole signer, int day, String slot) =>
      BookingRepository.slotId(signer, DateTime(2027, 1, day), slot);

  test('same signer, day and time give the same id', () {
    expect(id(SignerRole.president, 5, '9.00-10.00'),
        id(SignerRole.president, 5, '9.00-10.00'));
  });

  test('a different signer, day or time gives a different id', () {
    final base = id(SignerRole.president, 5, '9.00-10.00');
    expect(id(SignerRole.principal, 5, '9.00-10.00'), isNot(base));
    expect(id(SignerRole.president, 6, '9.00-10.00'), isNot(base));
    expect(id(SignerRole.president, 5, '11.00-12.00'), isNot(base));
  });
}