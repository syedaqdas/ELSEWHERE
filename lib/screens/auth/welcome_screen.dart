import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../routing/route_names.dart';
import '../../theme/elsewhere_colors.dart';
import '../../theme/elsewhere_spacing.dart';
import '../../theme/elsewhere_typography.dart';
import '../../utilities/constants.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/elsewhere_brand_mark.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/unconfigured_firebase_banner.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: AmbientBackdrop(
        intense: true,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 44).clamp(
                    0,
                    double.infinity,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const ElsewhereBrandMark(size: 32),
                        const SizedBox(width: 10),
                        Text(
                          AppConstants.appName,
                          style: ElsewhereTypography.wordmark(
                            size: 14,
                            letterSpacing: 3.4,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: ElsewhereColors.violetWash,
                            borderRadius: BorderRadius.circular(
                              ElsewhereSpacing.radiusPill,
                            ),
                            border: Border.all(
                              color: ElsewhereColors.lavender.withValues(
                                alpha: 0.3,
                              ),
                            ),
                          ),
                          child: Text(
                            'LOCAL EDITION',
                            style: ElsewhereTypography.mono(
                              size: 10,
                              color: ElsewhereColors.lavender,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '24 hours\nin someone\nelse’s world.',
                            style: textTheme.displayLarge?.copyWith(
                              fontSize: 44,
                              height: 1.05,
                              letterSpacing: -1.6,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Curate a quiet slice of your life — notes, music links, books, films, memes, and local gems — designed for anonymous same-age feed swaps at 9:00 AM IST.',
                            style: textTheme.bodyLarge?.copyWith(
                              color: ElsewhereColors.textSecondary,
                              height: 1.55,
                            ),
                          ),
                          const SizedBox(height: 24),
                          const GlassCard(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            gradient: ElsewhereColors.cardGlowGradient,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _HeroPillar(
                                  icon: Icons.visibility_off_outlined,
                                  label: 'Anonymous',
                                ),
                                _HeroPillar(
                                  icon: Icons.timelapse_rounded,
                                  label: '24h concept',
                                ),
                                _HeroPillar(
                                  icon: Icons.auto_awesome_outlined,
                                  label: 'Same age',
                                ),
                                _HeroPillar(
                                  icon: Icons.smartphone_outlined,
                                  label: 'On-device',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          const StandaloneModeBanner(),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        PrimaryButton(
                          label: 'Set up your local space',
                          icon: Icons.arrow_forward_rounded,
                          onPressed: () => context.push(RouteNames.onboarding),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: Text(
                            '18+ · No accounts, no tracking, no simulated strangers',
                            style: textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroPillar extends StatelessWidget {
  const _HeroPillar({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: ElsewhereColors.lavender),
        const SizedBox(height: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: ElsewhereColors.textSecondary,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}
