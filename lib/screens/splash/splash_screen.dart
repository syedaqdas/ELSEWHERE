import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/service_providers.dart';
import '../../routing/route_names.dart';
import '../../theme/elsewhere_colors.dart';
import '../../theme/elsewhere_typography.dart';
import '../../utilities/constants.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/elsewhere_brand_mark.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _routeAfterIntro();
  }

  Future<void> _routeAfterIntro() async {
    await Future<void>.delayed(const Duration(milliseconds: 950));
    if (!mounted) return;

    final userRepo = ref.read(userRepositoryProvider);
    final timeSvc = ref.read(serverTimeServiceProvider);
    await userRepo.syncAgeIfChanged(nowUtc: timeSvc.nowUtc());
    final user = await userRepo.fetchUser();
    if (!mounted) return;

    if (user != null && user.onboardingComplete) {
      context.go(RouteNames.home);
    } else {
      context.go(RouteNames.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ElsewhereColors.background,
      body: AmbientBackdrop(
        intense: true,
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ElsewhereBrandMark(size: 88, animate: true),
                const SizedBox(height: 26),
                Text(
                  AppConstants.appName,
                  style: ElsewhereTypography.wordmark(size: 24),
                ),
                const SizedBox(height: 10),
                Text(
                  AppConstants.tagline,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: ElsewhereColors.textSecondary,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
