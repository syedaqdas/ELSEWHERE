import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routing/route_names.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/empty_state_view.dart';

/// Remote registration is unavailable in the standalone offline release.
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AmbientBackdrop(
        child: EmptyStateView(
          icon: Icons.offline_pin_outlined,
          title: 'Local profile setup',
          subtitle:
              'Create your on-device alias and preferences through onboarding. No remote account is created.',
          ctaLabel: 'Open onboarding',
          onCta: () => context.go(RouteNames.onboarding),
        ),
      ),
    );
  }
}
