import 'package:elsewhere/utilities/pair_utils.dart';
import 'package:elsewhere/utilities/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('email validation', () {
      expect(Validators.email('user@domain.com'), isNull);
      expect(Validators.email('bad-email'), isNotNull);
      expect(Validators.email(''), isNotNull);
    });

    test('password strength validation', () {
      expect(Validators.password('Quiet2026'), isNull);
      expect(Validators.password('short1'), isNotNull);
      expect(Validators.password('onlyletters'), isNotNull);
      expect(Validators.password('123456789'), isNotNull);
    });

    test('username validation and reservation blocking', () {
      expect(Validators.username('quiet.orbit'), isNull);
      expect(Validators.username('@night_owl9'), isNull);
      expect(Validators.username('ab'), isNotNull);
      expect(Validators.username('bad space'), isNotNull);
      expect(Validators.username('admin'), isNotNull);
      expect(Validators.username('.dotstart'), isNotNull);
      expect(Validators.username('double..dot'), isNotNull);
    });

    test('strictly enforces 18+ age on DOB', () {
      final ref = DateTime.utc(2026, 12, 27, 5, 0);
      expect(Validators.dateOfBirth(DateTime.utc(2008, 12, 27), ref), isNull);
      expect(
        Validators.dateOfBirth(DateTime.utc(2008, 12, 28), ref),
        isNotNull,
      );
      expect(Validators.dateOfBirth(null, ref), isNotNull);
    });

    test('rejects insecure HTTP URLs and webpage image URLs', () {
      expect(Validators.httpsUrl('https://open.spotify.com/track/123'), isNull);
      expect(Validators.httpsUrl('http://example.com'), isNotNull);
      expect(Validators.httpsUrl('not-a-url'), isNotNull);
      expect(Validators.imageUrl('https://i.imgur.com/abc.jpg'), isNull);
      expect(Validators.imageUrl('https://example.com/page.html'), isNotNull);
      expect(Validators.imageUrl('http://i.imgur.com/abc.jpg'), isNotNull);
    });
  });

  group('PairUtils', () {
    test('orderedPair and sessionId are symmetric and deterministic', () {
      expect(PairUtils.orderedPair('b', 'a'), ('a', 'b'));
      expect(
        PairUtils.sessionId(cycleId: '2026-12-27', uidA: 'u2', uidB: 'u1'),
        PairUtils.sessionId(cycleId: '2026-12-27', uidA: 'u1', uidB: 'u2'),
      );
      expect(PairUtils.blockPairId('z', 'a'), 'a_z');
      expect(PairUtils.ageBucketId(22), 'age_22');
    });

    test('prevents self-pairing', () {
      expect(() => PairUtils.orderedPair('same', 'same'), throwsArgumentError);
    });
  });
}
