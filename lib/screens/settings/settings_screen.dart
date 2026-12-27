import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../providers/service_providers.dart';
import '../../routing/route_names.dart';
import '../../theme/elsewhere_colors.dart';
import '../../theme/elsewhere_spacing.dart';
import '../../theme/elsewhere_typography.dart';
import '../../utilities/constants.dart';
import '../../utilities/validators.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/glass_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(appUserStreamProvider).valueOrNull;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: AmbientBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
            children: [
              Text('Settings', style: textTheme.displaySmall),
              const SizedBox(height: 18),
              GlassCard(
                gradient: ElsewhereColors.cardGlowGradient,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: ElsewhereColors.violetWash,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: ElsewhereColors.lavender.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                          child: const Icon(
                            Icons.person_outline_rounded,
                            color: ElsewhereColors.lavender,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '@${user?.username ?? 'anonymous'}',
                                style: ElsewhereTypography.mono(
                                  size: 15,
                                  color: ElsewhereColors.textPrimary,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Stored locally on this device',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit alias',
                          icon: const Icon(Icons.edit_outlined, size: 19),
                          onPressed: user == null
                              ? null
                              : () => _showEditAliasDialog(
                                  context,
                                  ref,
                                  user.username,
                                ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _MiniStat(
                          label: 'Age cohort',
                          value: '${user?.age ?? '—'}',
                        ),
                        const SizedBox(width: 10),
                        _MiniStat(
                          label: 'Feed status',
                          value: (user?.feedPublished ?? false)
                              ? 'Ready'
                              : 'Draft',
                        ),
                        const SizedBox(width: 10),
                        _MiniStat(
                          label: 'Cards',
                          value: '${user?.publishedItemCount ?? 0}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const _SectionLabel('PERSONALIZE'),
              const SizedBox(height: 8),
              GlassCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _SettingsTile(
                      icon: Icons.auto_awesome_outlined,
                      title: 'Edit interests',
                      subtitle: '${user?.interests.length ?? 0} selected',
                      onTap: () => context.push(RouteNames.editInterests),
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      icon: Icons.edit_outlined,
                      title: 'Feed header & mood',
                      subtitle: 'Title, intro, and optional vibe hint',
                      onTap: () => context.push(RouteNames.editFeedMeta),
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      icon: Icons.visibility_outlined,
                      title: 'Preview personal feed',
                      subtitle: 'See how your curated cards appear',
                      onTap: () => context.push(RouteNames.previewFeed),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const _SectionLabel('LOCAL PREFERENCES'),
              const SizedBox(height: 8),
              GlassCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      value: user?.notificationsEnabled ?? true,
                      onChanged: user == null
                          ? null
                          : (val) => _updateNotifs(
                              ref,
                              enabled: val,
                              daily: user.dailyReminderEnabled,
                              alerts: user.exchangeAlertsEnabled,
                            ),
                      title: const Text('Exchange alerts preference'),
                      subtitle: const Text(
                        'Saved locally; push delivery requires a future online backend',
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      value: user?.dailyReminderEnabled ?? true,
                      onChanged: (user == null || !user.notificationsEnabled)
                          ? null
                          : (val) => _updateNotifs(
                              ref,
                              enabled: user.notificationsEnabled,
                              daily: val,
                              alerts: user.exchangeAlertsEnabled,
                            ),
                      title: const Text('9:00 AM IST rotation reminder'),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      value: user?.exchangeAlertsEnabled ?? true,
                      onChanged: (user == null || !user.notificationsEnabled)
                          ? null
                          : (val) => _updateNotifs(
                              ref,
                              enabled: user.notificationsEnabled,
                              daily: user.dailyReminderEnabled,
                              alerts: val,
                            ),
                      title: const Text('New match readiness notice'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const _SectionLabel('PRIVACY & INFO'),
              const SizedBox(height: 8),
              GlassCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      value: user?.privacyPauseMatching ?? false,
                      onChanged: user == null
                          ? null
                          : (val) async {
                              await ref
                                  .read(userRepositoryProvider)
                                  .updatePrivacyPauseMatching(paused: val);
                            },
                      title: const Text('Opt out of future matching'),
                      subtitle: const Text(
                        'Saved preference for when online exchanges launch',
                      ),
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      icon: Icons.block_rounded,
                      title: 'Blocked users',
                      subtitle: 'Available when online exchanges launch',
                      onTap: () => context.push(RouteNames.blockedUsers),
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      icon: Icons.shield_outlined,
                      title: 'Privacy & local storage',
                      subtitle:
                          'Permissions, external links, and device storage',
                      onTap: () => context.push(RouteNames.privacyInfo),
                    ),
                    const Divider(height: 1),
                    _SettingsTile(
                      icon: Icons.info_outline_rounded,
                      title: 'About ELSEWHERE',
                      subtitle:
                          'Version ${AppConstants.appVersion} · Local Edition',
                      onTap: () => context.push(RouteNames.about),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              GlassCard(
                padding: EdgeInsets.zero,
                borderColor: ElsewhereColors.danger.withValues(alpha: 0.25),
                child: _SettingsTile(
                  icon: Icons.delete_forever_outlined,
                  title: 'Erase local data',
                  subtitle: 'Clear alias, birth date, preferences, and feed',
                  iconColor: ElsewhereColors.danger,
                  titleColor: ElsewhereColors.danger,
                  onTap: () => context.push(RouteNames.deleteAccount),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _updateNotifs(
    WidgetRef ref, {
    required bool enabled,
    required bool daily,
    required bool alerts,
  }) async {
    await ref
        .read(userRepositoryProvider)
        .updateNotificationPreferences(
          notificationsEnabled: enabled,
          dailyReminderEnabled: daily,
          exchangeAlertsEnabled: alerts,
        );
  }

  Future<void> _showEditAliasDialog(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final controller = TextEditingController(text: current);
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit local alias'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autocorrect: false,
            validator: Validators.username,
            decoration: const InputDecoration(
              labelText: 'Anonymous username',
              prefixIcon: Icon(Icons.alternate_email_rounded),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(ctx).pop(true);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true) {
      await ref
          .read(localProfileControllerProvider.notifier)
          .updateUsername(controller.text);
    }
    controller.dispose();
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          letterSpacing: 1.2,
          color: ElsewhereColors.textTertiary,
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: ElsewhereColors.surfaceBlack,
          borderRadius: BorderRadius.circular(ElsewhereSpacing.radiusSm),
          border: Border.all(color: ElsewhereColors.border),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: ElsewhereColors.lavenderSoft,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
    this.titleColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? ElsewhereColors.lavender,
        size: 21,
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: titleColor ?? ElsewhereColors.textPrimary,
        ),
      ),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: ElsewhereColors.textTertiary,
      ),
      onTap: onTap,
    );
  }
}
