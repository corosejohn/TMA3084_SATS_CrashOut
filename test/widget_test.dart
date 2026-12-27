import 'package:flutter_test/flutter_test.dart';
import 'package:sats_app/theme/sats_theme.dart';
import 'package:sats_app/models/app_user.dart';

void main() {
  test('SATS roles and theme palette are configured', () {
    expect(SatsRole.values.length, 4);
    expect(SatsRole.fromId('president'), SatsRole.president);
    expect(SatsRole.fromId('secretary'), SatsRole.secretary);
    expect(SatsRole.fromId('treasurer'), SatsRole.treasurer);
    expect(SatsRole.fromId('jpk_committee'), SatsRole.jpkCommittee);
    expect(SatsColors.primary.toARGB32(), 0xFF0BB0CF);
  });
}