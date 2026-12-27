import 'package:elsewhere/models/active_pair.dart';
import 'package:elsewhere/models/app_user.dart';
import 'package:elsewhere/models/exchange_session.dart';
import 'package:elsewhere/models/feed_item.dart';
import 'package:elsewhere/models/match_ticket.dart';
import 'package:elsewhere/models/private_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t0 = DateTime.utc(2026, 12, 27, 3, 30);
  final t1 = DateTime.utc(2026, 12, 28, 3, 30);

  test('AppUser round-trip never leaks email or DOB fields', () {
    final user = AppUser(
      uid: 'u1',
      username: 'paper.moon',
      age: 23,
      interests: const ['Cinema', 'Poetry'],
      contentPreferences: const ['Film picks'],
      onboardingComplete: true,
      feedPublished: true,
      publishedItemCount: 3,
      notificationsEnabled: true,
      dailyReminderEnabled: false,
      exchangeAlertsEnabled: true,
      privacyPauseMatching: false,
      recentPartnerIds: const ['u9'],
      totalExchanges: 4,
      createdAt: t0,
      updatedAt: t0,
    );

    final map = user.toMap();
    expect(map.containsKey('email'), isFalse);
    expect(map.containsKey('dateOfBirth'), isFalse);

    final restored = AppUser.fromMap(map);
    expect(restored.username, 'paper.moon');
    expect(restored.age, 23);
    expect(restored.recentPartnerIds, ['u9']);
  });

  test('PrivateProfile stores DOB and adult confirmation separately', () {
    final p = PrivateProfile(
      uid: 'u1',
      email: 'private@example.com',
      dateOfBirthIso: '2003-05-14',
      birthMonthDay: '05-14',
      adultConfirmed: true,
      createdAt: t0,
      updatedAt: t0,
    );
    final restored = PrivateProfile.fromMap(p.toMap());
    expect(restored.dateOfBirthIso, '2003-05-14');
    expect(restored.adultConfirmed, isTrue);
  });

  test('FeedItem round-trip preserves type, URLs, and orderIndex', () {
    final item = FeedItem(
      id: 'i1',
      ownerUid: 'u1',
      type: FeedItemType.music,
      title: 'Midnight City',
      body: 'Windows down.',
      linkUrl: 'https://open.spotify.com/track/1',
      tag: 'synth',
      orderIndex: 2,
      createdAt: t0,
      updatedAt: t0,
    );
    final restored = FeedItem.fromMap(item.toMap());
    expect(restored.type, FeedItemType.music);
    expect(restored.linkUrl, 'https://open.spotify.com/track/1');
    expect(restored.orderIndex, 2);
  });

  test('ExchangeSession and ActivePair enforce live window and status', () {
    final session = ExchangeSession(
      id: '2026-12-27_u1_u2',
      cycleId: '2026-12-27',
      age: 22,
      userAUid: 'u1',
      userBUid: 'u2',
      userAUsername: 'alpha',
      userBUsername: 'beta',
      status: ExchangeSessionStatus.active,
      startsAt: t0,
      endsAt: t1,
      createdAt: t0,
      createdByUid: 'u1',
    );
    expect(session.isLiveAt(t0), isTrue);
    expect(session.isLiveAt(t1), isFalse);
    expect(session.partnerUidFor('u1'), 'u2');
    expect(session.partnerUsernameFor('u2'), 'alpha');

    final blockedPair = ActivePair(
      cycleId: '2026-12-27',
      sessionId: session.id,
      partnerUid: 'u2',
      partnerUsername: 'beta',
      age: 22,
      status: 'blocked',
      startsAt: t0,
      endsAt: t1,
      updatedAt: t0,
    );
    expect(blockedPair.isLiveAt(t0), isFalse);
  });

  test('MatchTicket round-trip preserves waiting status', () {
    final t = MatchTicket(
      uid: 'u1',
      username: 'alpha',
      age: 21,
      cycleId: '2026-12-27',
      status: MatchTicketStatus.waiting,
      randomSortKey: 0.42,
      startsAt: t0,
      endsAt: t1,
      createdAt: t0,
    );
    final restored = MatchTicket.fromMap(t.toMap());
    expect(restored.status, MatchTicketStatus.waiting);
    expect(restored.randomSortKey, 0.42);
  });
}
