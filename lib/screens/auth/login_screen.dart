import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routing/route_names.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/empty_state_view.dart';

/// Remote login is unavailable in the standalone offline release.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AmbientBackdrop(
        child: EmptyStateView(
          icon: Icons.offline_pin_outlined,
          title: 'No account sign-in needed',
          subtitle:
              'This standalone edition stores your curated feed locally on your device without cloud accounts or servers.',
          ctaLabel: 'Continue',
          onCta: () => context.go(RouteNames.welcome),
        ),
      ),
    );
  }
}
