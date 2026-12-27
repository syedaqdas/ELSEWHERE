import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routing/route_names.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/empty_state_view.dart';

/// Password reset is unavailable in the standalone offline release.
class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AmbientBackdrop(
        child: EmptyStateView(
          icon: Icons.lock_open_rounded,
          title: 'No password stored',
          subtitle:
              'ELSEWHERE standalone mode does not collect emails or passwords.',
          ctaLabel: 'Back home',
          onCta: () => context.go(RouteNames.welcome),
        ),
      ),
    );
  }
}
