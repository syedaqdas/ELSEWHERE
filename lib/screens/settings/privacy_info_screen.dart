import 'package:flutter/material.dart';

import '../../theme/elsewhere_colors.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/glass_card.dart';

class PrivacyInfoScreen extends StatelessWidget {
  const PrivacyInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const sections = [
      (
        Icons.smartphone_outlined,
        '100% on-device storage',
        'Your local alias, private date of birth, interests, preferences, and curated feed cards are stored strictly on this device using Android app-private storage (`allowBackup="false"`).',
      ),
      (
        Icons.cloud_off_rounded,
        'No cloud backend connected',
        'This production standalone release bundles no Firebase SDK, no analytics SDK, no advertising SDK, and no user account servers. No personal data leaves your device automatically.',
      ),
      (
        Icons.link_rounded,
        'Why INTERNET permission exists',
        'Used strictly when you add optional HTTPS meme image URLs (loaded directly from that image host) or explicitly tap an external HTTPS music/web link. Cleartext HTTP is disabled.',
      ),
      (
        Icons.visibility_off_outlined,
        'No fake social activity',
        'Real-user pairing, cross-device feed exchange, and server-verified 9:00 AM IST rotations require a future online backend. This release never fabricates matches or stranger feeds.',
      ),
      (
        Icons.delete_outline_rounded,
        'Instant erasure',
        'Use Settings → Erase local data at any time to wipe your alias, birth date, preferences, and feed immediately.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & local storage')),
      body: AmbientBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Transparent, private, and strictly local.',
                style: textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              ...sections.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(s.$1, color: ElsewhereColors.lavender, size: 21),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.$2, style: textTheme.titleMedium),
                              const SizedBox(height: 6),
                              Text(
                                s.$3,
                                style: textTheme.bodySmall?.copyWith(
                                  color: ElsewhereColors.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
