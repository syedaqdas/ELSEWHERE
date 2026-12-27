import 'package:flutter/material.dart';

import '../../theme/elsewhere_colors.dart';
import '../../theme/elsewhere_typography.dart';
import '../../utilities/constants.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/elsewhere_brand_mark.dart';
import '../../widgets/glass_card.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('About ELSEWHERE')),
      body: AmbientBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 16),
              const Center(child: ElsewhereBrandMark(size: 80)),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  AppConstants.appName,
                  style: ElsewhereTypography.wordmark(size: 22),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: Text(
                  AppConstants.tagline,
                  style: textTheme.bodyMedium?.copyWith(
                    color: ElsewhereColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              const GlassCard(
                child: Column(
                  children: [
                    _InfoRow(
                      label: 'Version',
                      value: '${AppConstants.appVersion} (1)',
                    ),
                    Divider(height: 22),
                    _InfoRow(label: 'Package ID', value: AppConstants.appId),
                    Divider(height: 22),
                    _InfoRow(label: 'Edition', value: 'Standalone Local'),
                    Divider(height: 22),
                    _InfoRow(
                      label: 'Daily cycle',
                      value: '9:00 AM IST (device clock)',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GlassCard(
                child: Text(
                  'ELSEWHERE exists for quiet curiosity: curating playlists, essays, jokes, and late-night thoughts without clout, public profiles, or permanence. Live cross-device exchanges require a future online backend.',
                  style: textTheme.bodyMedium?.copyWith(height: 1.55),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        const Spacer(),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(color: ElsewhereColors.lavenderSoft),
        ),
      ],
    );
  }
}
