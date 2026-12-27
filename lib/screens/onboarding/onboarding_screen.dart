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
import '../../widgets/age_dob_picker.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/elsewhere_brand_mark.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/interest_chip.dart';
import '../../widgets/primary_button.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  final _profileFormKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();

  int _pageIndex = 0;
  DateTime? _dob;
  String? _dobError;
  bool _adultConfirmed = false;
  final Set<String> _interests = {};
  final Set<String> _contentPrefs = {};

  @override
  void dispose() {
    _pageController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  void _next() {
    if (_pageIndex == 2) {
      final nowUtc = ref.read(serverTimeServiceProvider).nowUtc();
      final dobErr = Validators.dateOfBirth(_dob, nowUtc);
      setState(() => _dobError = dobErr);

      final formValid = _profileFormKey.currentState?.validate() ?? false;
      if (!formValid || dobErr != null) return;
      if (!_adultConfirmed) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Confirm that you are at least 18 years old.'),
          ),
        );
        return;
      }
    }

    if (_pageIndex < 3) {
      FocusScope.of(context).unfocus();
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _finish() async {
    if (_interests.length < AppConstants.minInterests) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pick at least ${AppConstants.minInterests} interests to shape your corner.',
          ),
        ),
      );
      return;
    }

    final ok = await ref
        .read(localProfileControllerProvider.notifier)
        .completeLocalSetup(
          username: _usernameController.text,
          dateOfBirth: _dob!,
          interests: _interests.toList(),
          contentPreferences: _contentPrefs.toList(),
        );

    if (ok && mounted) {
      context.go(RouteNames.home);
    } else if (mounted) {
      final err = ref.read(localProfileControllerProvider).error;
      if (err != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(err)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(localProfileControllerProvider);
    final nowUtc = ref.read(serverTimeServiceProvider).nowUtc();

    return Scaffold(
      body: AmbientBackdrop(
        intense: _pageIndex == 0 || _pageIndex == 3,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () {
                        if (_pageIndex > 0) {
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutCubic,
                          );
                        } else {
                          context.pop();
                        }
                      },
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(4, (i) {
                          final active = i == _pageIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: active ? 24 : 7,
                            height: 6,
                            decoration: BoxDecoration(
                              color: active
                                  ? ElsewhereColors.lavender
                                  : ElsewhereColors.borderStrong,
                              borderRadius: BorderRadius.circular(
                                ElsewhereSpacing.radiusPill,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (idx) => setState(() => _pageIndex = idx),
                  children: [
                    const _ConceptPage(),
                    const _AnonymityPage(),
                    _LocalProfilePage(
                      formKey: _profileFormKey,
                      usernameController: _usernameController,
                      dob: _dob,
                      dobError: _dobError,
                      adultConfirmed: _adultConfirmed,
                      referenceUtc: nowUtc,
                      onDobChanged: (dt) => setState(() {
                        _dob = dt;
                        _dobError = Validators.dateOfBirth(dt, nowUtc);
                      }),
                      onAdultChanged: (val) =>
                          setState(() => _adultConfirmed = val),
                    ),
                    _InterestsPage(
                      selectedInterests: _interests,
                      selectedPrefs: _contentPrefs,
                      onToggleInterest: (item) {
                        setState(() {
                          if (_interests.contains(item)) {
                            _interests.remove(item);
                          } else if (_interests.length <
                              AppConstants.maxInterests) {
                            _interests.add(item);
                          }
                        });
                      },
                      onTogglePref: (item) {
                        setState(() {
                          if (_contentPrefs.contains(item)) {
                            _contentPrefs.remove(item);
                          } else {
                            _contentPrefs.add(item);
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
                child: PrimaryButton(
                  label: _pageIndex == 3 ? 'Enter ELSEWHERE' : 'Continue',
                  isLoading: profileState.isLoading,
                  icon: _pageIndex == 3
                      ? Icons.north_east_rounded
                      : Icons.arrow_forward_rounded,
                  onPressed: _pageIndex == 3 ? _finish : _next,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConceptPage extends StatelessWidget {
  const _ConceptPage();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          const ElsewhereBrandMark(size: 72, animate: true),
          const SizedBox(height: 28),
          Text(
            'DAILY EXCHANGE CONCEPT',
            style: ElsewhereTypography.mono(
              size: 11.5,
              color: ElsewhereColors.lavender,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'One stranger.\nOne feed.\n24 hours.',
            style: textTheme.displayLarge?.copyWith(height: 1.06),
          ),
          const SizedBox(height: 18),
          Text(
            'ELSEWHERE is built around swapping curated slices of life every day at 9:00 AM IST with someone your exact age. Zero DMs, zero followers, zero identity reveal.',
            style: textTheme.bodyLarge?.copyWith(
              color: ElsewhereColors.textSecondary,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 24),
          const GlassCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.offline_pin_outlined,
                  color: ElsewhereColors.lavender,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'This standalone edition saves everything locally on your device. Live stranger matching and cross-device sharing will activate only when an online backend is added.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnonymityPage extends StatelessWidget {
  const _AnonymityPage();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text('Privacy by design.', style: textTheme.displaySmall),
          const SizedBox(height: 10),
          Text(
            'No email required. No passwords stored. No tracking SDKs or cloud sync.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          const _RuleTile(
            icon: Icons.smartphone_outlined,
            title: 'Stored strictly on this device',
            body:
                'Your alias, age cohort, interests, and feed cards remain inside local app storage with Android backup disabled.',
          ),
          const SizedBox(height: 12),
          const _RuleTile(
            icon: Icons.visibility_off_outlined,
            title: 'Zero fake social activity',
            body:
                'This app never generates mock strangers, fake matches, or simulated notifications.',
          ),
          const SizedBox(height: 12),
          const _RuleTile(
            icon: Icons.link_rounded,
            title: 'HTTPS links & optional images',
            body:
                'External links open outside the app only when tapped. HTTPS meme image URLs contact their host when rendered.',
          ),
          const SizedBox(height: 12),
          const _RuleTile(
            icon: Icons.delete_outline_rounded,
            title: 'Erase everything anytime',
            body:
                'Reset your entire local workspace instantly in Settings → Erase local data.',
          ),
        ],
      ),
    );
  }
}

class _RuleTile extends StatelessWidget {
  const _RuleTile({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: ElsewhereColors.violetWash,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 19, color: ElsewhereColors.lavender),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(body, style: textTheme.bodySmall?.copyWith(height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LocalProfilePage extends StatelessWidget {
  const _LocalProfilePage({
    required this.formKey,
    required this.usernameController,
    required this.dob,
    required this.dobError,
    required this.adultConfirmed,
    required this.referenceUtc,
    required this.onDobChanged,
    required this.onAdultChanged,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController usernameController;
  final DateTime? dob;
  final String? dobError;
  final bool adultConfirmed;
  final DateTime referenceUtc;
  final ValueChanged<DateTime> onDobChanged;
  final ValueChanged<bool> onAdultChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
      child: Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your local alias', style: textTheme.displaySmall),
            const SizedBox(height: 8),
            Text(
              'Stored exclusively on this device to preview how your curated feed will appear.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: usernameController,
              textInputAction: TextInputAction.done,
              autocorrect: false,
              validator: Validators.username,
              decoration: const InputDecoration(
                labelText: 'Anonymous username',
                hintText: 'quiet.orbit',
                prefixIcon: Icon(Icons.alternate_email_rounded),
                helperText: '3–20 chars · lowercase letters, numbers, . or _',
              ),
            ),
            const SizedBox(height: 18),
            AgeDobPicker(
              selectedDate: dob,
              referenceUtc: referenceUtc,
              errorText: dobError,
              onChanged: onDobChanged,
            ),
            const SizedBox(height: 18),
            CheckboxListTile(
              value: adultConfirmed,
              onChanged: (v) => onAdultChanged(v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              activeColor: ElsewhereColors.lavender,
              checkColor: ElsewhereColors.textInverse,
              title: Text(
                'I confirm I am 18 years or older. My birth date stays privately on this device and is never sent anywhere.',
                style: textTheme.bodySmall?.copyWith(
                  color: ElsewhereColors.textSecondary,
                  height: 1.45,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InterestsPage extends StatelessWidget {
  const _InterestsPage({
    required this.selectedInterests,
    required this.selectedPrefs,
    required this.onToggleInterest,
    required this.onTogglePref,
  });

  final Set<String> selectedInterests;
  final Set<String> selectedPrefs;
  final ValueChanged<String> onToggleInterest;
  final ValueChanged<String> onTogglePref;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('What shapes your world?', style: textTheme.displaySmall),
          const SizedBox(height: 8),
          Text(
            'Choose ${AppConstants.minInterests}–${AppConstants.maxInterests} interests (${selectedInterests.length}/${AppConstants.maxInterests} picked).',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConstants.interestsCatalog.map((interest) {
              return InterestChip(
                label: interest,
                selected: selectedInterests.contains(interest),
                onTap: () => onToggleInterest(interest),
              );
            }).toList(),
          ),
          const SizedBox(height: 26),
          Text('What do you love discovering?', style: textTheme.titleLarge),
          const SizedBox(height: 6),
          Text(
            'Optional preferences saved locally for your feed profile.',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AppConstants.contentPreferencesCatalog.map((pref) {
              return InterestChip(
                label: pref,
                selected: selectedPrefs.contains(pref),
                onTap: () => onTogglePref(pref),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
