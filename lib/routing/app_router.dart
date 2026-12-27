import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/feed_item.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/welcome_screen.dart';
import '../screens/exchange/feed_item_detail_screen.dart';
import '../screens/feed/edit_feed_item_screen.dart';
import '../screens/feed/edit_feed_meta_screen.dart';
import '../screens/feed/preview_feed_screen.dart';
import '../screens/home/main_shell_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/settings/about_screen.dart';
import '../screens/settings/blocked_users_screen.dart';
import '../screens/settings/delete_account_screen.dart';
import '../screens/settings/edit_interests_screen.dart';
import '../screens/settings/privacy_info_screen.dart';
import '../screens/splash/splash_screen.dart';
import 'route_names.dart';

class FeedItemDetailArgs {
  const FeedItemDetailArgs({
    required this.item,
    required this.ownerUsername,
    required this.ownerUid,
    this.isReadOnlyStranger = false,
    this.sessionId,
    this.cycleId,
  });

  final FeedItem item;
  final String ownerUsername;
  final String ownerUid;
  final bool isReadOnlyStranger;
  final String? sessionId;
  final String? cycleId;
}

CustomTransitionPage<void> _fadeSlidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 260),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final routerRefreshProvider = ChangeNotifierProvider<_RouterRefreshNotifier>((
  ref,
) {
  final notifier = _RouterRefreshNotifier();
  ref.listen(appUserStreamProvider, (_, _) => notifier.notify());
  return notifier;
});

class _RouterRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ref.watch(routerRefreshProvider);

  return GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (loc == RouteNames.splash) return null;

      final appUserAsync = ref.read(appUserStreamProvider);
      if (appUserAsync.isLoading) return null;

      final user = appUserAsync.valueOrNull;
      final isSetupRoute =
          loc == RouteNames.welcome || loc == RouteNames.onboarding;

      // Redirect legacy auth routes cleanly to standalone welcome/onboarding.
      if (loc == RouteNames.login ||
          loc == RouteNames.register ||
          loc == RouteNames.forgotPassword) {
        return user == null ? RouteNames.welcome : RouteNames.home;
      }

      if (user == null || !user.onboardingComplete) {
        return isSetupRoute ? null : RouteNames.welcome;
      }

      if (isSetupRoute) {
        return RouteNames.home;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: RouteNames.splash,
        pageBuilder: (_, state) => _fadeSlidePage(state, const SplashScreen()),
      ),
      GoRoute(
        path: RouteNames.welcome,
        pageBuilder: (_, state) => _fadeSlidePage(state, const WelcomeScreen()),
      ),
      GoRoute(
        path: RouteNames.onboarding,
        pageBuilder: (_, state) =>
            _fadeSlidePage(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: RouteNames.home,
        pageBuilder: (_, state) =>
            _fadeSlidePage(state, const MainShellScreen()),
      ),
      GoRoute(
        path: RouteNames.itemDetail,
        pageBuilder: (_, state) {
          final args = state.extra as FeedItemDetailArgs;
          return _fadeSlidePage(state, FeedItemDetailScreen(args: args));
        },
      ),
      GoRoute(
        path: RouteNames.editFeedMeta,
        pageBuilder: (_, state) =>
            _fadeSlidePage(state, const EditFeedMetaScreen()),
      ),
      GoRoute(
        path: RouteNames.editFeedItem,
        pageBuilder: (_, state) {
          final existing = state.extra as FeedItem?;
          return _fadeSlidePage(
            state,
            EditFeedItemScreen(existingItem: existing),
          );
        },
      ),
      GoRoute(
        path: RouteNames.previewFeed,
        pageBuilder: (_, state) =>
            _fadeSlidePage(state, const PreviewFeedScreen()),
      ),
      GoRoute(
        path: RouteNames.editInterests,
        pageBuilder: (_, state) =>
            _fadeSlidePage(state, const EditInterestsScreen()),
      ),
      GoRoute(
        path: RouteNames.blockedUsers,
        pageBuilder: (_, state) =>
            _fadeSlidePage(state, const BlockedUsersScreen()),
      ),
      GoRoute(
        path: RouteNames.privacyInfo,
        pageBuilder: (_, state) =>
            _fadeSlidePage(state, const PrivacyInfoScreen()),
      ),
      GoRoute(
        path: RouteNames.about,
        pageBuilder: (_, state) => _fadeSlidePage(state, const AboutScreen()),
      ),
      GoRoute(
        path: RouteNames.deleteAccount,
        pageBuilder: (_, state) =>
            _fadeSlidePage(state, const DeleteAccountScreen()),
      ),
    ],
  );
});
