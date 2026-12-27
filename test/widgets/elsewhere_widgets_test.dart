import 'package:elsewhere/models/feed_item.dart';
import 'package:elsewhere/repositories/feed_repository.dart';
import 'package:elsewhere/repositories/user_repository.dart';
import 'package:elsewhere/screens/auth/welcome_screen.dart';
import 'package:elsewhere/screens/exchange/exchange_screen.dart';
import 'package:elsewhere/services/local_preferences_service.dart';
import 'package:elsewhere/providers/service_providers.dart';
import 'package:elsewhere/theme/elsewhere_theme.dart';
import 'package:elsewhere/widgets/countdown_pill.dart';
import 'package:elsewhere/widgets/feed_item_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test(
    'LocalUserRepository & LocalFeedRepository persist across instances',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final localPrefs = LocalPreferencesService(prefs);

      final userRepo1 = LocalUserRepository(localPrefs);
      final created = await userRepo1.createLocalProfile(
        username: 'night.owl',
        dateOfBirth: DateTime.utc(2002, 5, 14),
        interests: const ['Cinema', 'Poetry'],
        contentPreferences: const ['Film picks'],
        nowUtc: DateTime.utc(2026, 12, 27, 6, 0),
      );
      expect(created.username, 'night.owl');
      expect(created.age, 24);
      expect(created.onboardingComplete, isTrue);

      final feedRepo1 = LocalFeedRepository(localPrefs);
      final itemA = await feedRepo1.addItem(
        ownerUid: created.uid,
        type: FeedItemType.text,
        title: 'First note',
        body: 'Quiet Sunday.',
      );
      final itemB = await feedRepo1.addItem(
        ownerUid: created.uid,
        type: FeedItemType.music,
        title: 'Night Drive',
        body: 'Headphones recommended.',
        linkUrl: 'https://open.spotify.com/track/123',
      );
      await feedRepo1.reorderItems([itemB, itemA]);
      await feedRepo1.setPublished(true);
      await feedRepo1.updateItem(itemA.copyWith(title: 'Updated first note'));
      userRepo1.dispose();
      feedRepo1.dispose();

      // Simulate app restart with fresh repository instances over same prefs.
      final userRepo2 = LocalUserRepository(localPrefs);
      final feedRepo2 = LocalFeedRepository(localPrefs);
      final restoredUser = await userRepo2.fetchUser();
      final restoredMeta = await feedRepo2.fetchFeedMetadata();
      final restoredItems = await feedRepo2.fetchFeedItems();

      expect(restoredUser?.username, 'night.owl');
      expect(restoredMeta?.isPublished, isTrue);
      expect(restoredItems.length, 2);
      expect(restoredItems[0].id, itemB.id);
      expect(restoredItems[1].title, 'Updated first note');

      await feedRepo2.deleteItem(itemB.id);
      expect((await feedRepo2.fetchFeedItems()).length, 1);

      await userRepo2.clearLocalProfile();
      expect(await userRepo2.fetchUser(), isNull);
      userRepo2.dispose();
      feedRepo2.dispose();
    },
  );

  testWidgets('CountdownPill displays formatted remaining time', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ElsewhereTheme.dark(),
        home: const Scaffold(
          body: CountdownPill(
            remaining: Duration(hours: 14, minutes: 32, seconds: 5),
            serverSynced: false,
          ),
        ),
      ),
    );
    expect(find.text('14:32:05'), findsOneWidget);
  });

  testWidgets('FeedItemCard renders type badge, title, body, and link', (
    tester,
  ) async {
    final item = FeedItem(
      id: '1',
      ownerUid: 'local_1',
      type: FeedItemType.book,
      title: 'Invisible Cities',
      body: 'Every city is made of memory and desire.',
      linkUrl: 'https://www.goodreads.com/book/show/9809.Invisible_Cities',
      tag: 'calvino',
      orderIndex: 0,
      createdAt: DateTime.utc(2026, 12, 27),
      updatedAt: DateTime.utc(2026, 12, 27),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ElsewhereTheme.dark(),
        home: Scaffold(body: FeedItemCard(item: item)),
      ),
    );

    expect(find.text('BOOK'), findsOneWidget);
    expect(find.text('Invisible Cities'), findsOneWidget);
    expect(find.text('#calvino'), findsOneWidget);
    expect(find.text('Goodreads'), findsOneWidget);
  });

  testWidgets(
    'WelcomeScreen shows standalone edition notice with no Firebase banner',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: ElsewhereTheme.dark(), home: const WelcomeScreen()),
      );

      expect(find.text('Standalone Local Edition'), findsOneWidget);
      expect(find.text('Set up your local space'), findsOneWidget);
      expect(find.textContaining('Firebase'), findsNothing);
    },
  );

  testWidgets('ExchangeScreen honestly discloses standalone offline mode', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: ElsewhereTheme.dark(),
          home: ExchangeScreen(onJumpToMyFeed: () {}),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('STANDALONE LOCAL EDITION'), findsOneWidget);
    expect(find.text('Live stranger exchanges are offline'), findsOneWidget);
    expect(find.textContaining('device clock'), findsOneWidget);
    expect(find.textContaining('Firebase'), findsNothing);
  });
}
