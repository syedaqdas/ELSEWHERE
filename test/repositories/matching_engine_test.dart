import 'dart:math';

import 'package:elsewhere/models/match_ticket.dart';
import 'package:elsewhere/repositories/exchange_repository.dart';
import 'package:elsewhere/utilities/pair_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime.utc(2026, 12, 27, 3, 30);
  final end = DateTime.utc(2026, 12, 28, 3, 30);

  MatchTicket ticket(
    String uid, {
    int age = 22,
    String cycleId = '2026-12-27',
    MatchTicketStatus status = MatchTicketStatus.waiting,
  }) {
    return MatchTicket(
      uid: uid,
      username: 'user_$uid',
      age: age,
      cycleId: cycleId,
      status: status,
      randomSortKey: 0.5,
      startsAt: start,
      endsAt: end,
      createdAt: start,
    );
  }

  group('MatchingSelector invariants', () {
    test('never matches a user with themselves', () {
      final pick = MatchingSelector.selectCandidate(
        myUid: 'me',
        myAge: 22,
        cycleId: '2026-12-27',
        candidates: [ticket('me')],
        blockedUids: const {},
        recentPartnerIds: const [],
        random: Random(1),
      );
      expect(pick, isNull);
    });

    test('matches strictly exact same age and ignores other ages', () {
      final pick = MatchingSelector.selectCandidate(
        myUid: 'me',
        myAge: 22,
        cycleId: '2026-12-27',
        candidates: [ticket('younger', age: 21), ticket('older', age: 23)],
        blockedUids: const {},
        recentPartnerIds: const [],
        random: Random(1),
      );
      expect(pick, isNull);

      final exact = MatchingSelector.selectCandidate(
        myUid: 'me',
        myAge: 22,
        cycleId: '2026-12-27',
        candidates: [
          ticket('younger', age: 21),
          ticket('match', age: 22),
          ticket('older', age: 23),
        ],
        blockedUids: const {},
        recentPartnerIds: const [],
        random: Random(1),
      );
      expect(exact?.uid, 'match');
    });

    test('ignores matched or cancelled tickets and wrong cycle tickets', () {
      final pick = MatchingSelector.selectCandidate(
        myUid: 'me',
        myAge: 22,
        cycleId: '2026-12-27',
        candidates: [
          ticket('already_matched', status: MatchTicketStatus.matched),
          ticket('cancelled', status: MatchTicketStatus.cancelled),
          ticket('stale_cycle', cycleId: '2026-12-26'),
        ],
        blockedUids: const {},
        recentPartnerIds: const [],
        random: Random(1),
      );
      expect(pick, isNull);
    });

    test('never matches blocked users', () {
      final pick = MatchingSelector.selectCandidate(
        myUid: 'me',
        myAge: 22,
        cycleId: '2026-12-27',
        candidates: [ticket('blocked_peer')],
        blockedUids: const {'blocked_peer'},
        recentPartnerIds: const [],
        random: Random(1),
      );
      expect(pick, isNull);
    });

    test('avoids recently repeated partners when fresh candidate exists', () {
      final pick = MatchingSelector.selectCandidate(
        myUid: 'me',
        myAge: 22,
        cycleId: '2026-12-27',
        candidates: [ticket('yesterday'), ticket('fresh')],
        blockedUids: const {},
        recentPartnerIds: const ['yesterday'],
        random: Random(0),
      );
      expect(pick?.uid, 'fresh');
    });

    test('leaves user unmatched rather than immediately repeating partner', () {
      final pick = MatchingSelector.selectCandidate(
        myUid: 'me',
        myAge: 22,
        cycleId: '2026-12-27',
        candidates: [ticket('yesterday')],
        blockedUids: const {},
        recentPartnerIds: const ['yesterday'],
        random: Random(0),
      );
      expect(pick, isNull);
    });

    test(
      'late arrival claims waiting ticket deterministically with one session id',
      () {
        final waitingPool = [ticket('early_bird')];
        final pickedByLate = MatchingSelector.selectCandidate(
          myUid: 'late_arrival',
          myAge: 22,
          cycleId: '2026-12-27',
          candidates: waitingPool,
          blockedUids: const {},
          recentPartnerIds: const [],
          random: Random(42),
        );
        expect(pickedByLate?.uid, 'early_bird');

        final sid1 = PairUtils.sessionId(
          cycleId: '2026-12-27',
          uidA: 'early_bird',
          uidB: 'late_arrival',
        );
        final sid2 = PairUtils.sessionId(
          cycleId: '2026-12-27',
          uidA: 'late_arrival',
          uidB: 'early_bird',
        );
        expect(sid1, sid2);
      },
    );

    test('odd pool leaves exactly one unmatched user waiting', () {
      final pool = [ticket('a'), ticket('b'), ticket('c')];
      final paired = <String>{};
      final first = MatchingSelector.selectCandidate(
        myUid: 'a',
        myAge: 22,
        cycleId: '2026-12-27',
        candidates: pool,
        blockedUids: const {},
        recentPartnerIds: const [],
        random: Random(3),
      )!;
      paired.addAll(['a', first.uid]);

      final remainingWaiting = pool
          .where((t) => !paired.contains(t.uid))
          .toList();
      expect(remainingWaiting.length, 1);

      final secondAttempt = MatchingSelector.selectCandidate(
        myUid: remainingWaiting.single.uid,
        myAge: 22,
        cycleId: '2026-12-27',
        candidates: remainingWaiting,
        blockedUids: const {},
        recentPartnerIds: const [],
        random: Random(3),
      );
      expect(secondAttempt, isNull);
    });
  });
}
