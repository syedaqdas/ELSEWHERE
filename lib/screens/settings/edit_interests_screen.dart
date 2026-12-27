import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../utilities/constants.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/interest_chip.dart';
import '../../widgets/primary_button.dart';

class EditInterestsScreen extends ConsumerStatefulWidget {
  const EditInterestsScreen({super.key});

  @override
  ConsumerState<EditInterestsScreen> createState() =>
      _EditInterestsScreenState();
}

class _EditInterestsScreenState extends ConsumerState<EditInterestsScreen> {
  final Set<String> _interests = {};
  final Set<String> _prefs = {};
  bool _loaded = false;

  Future<void> _save() async {
    if (_interests.length < AppConstants.minInterests) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Choose at least ${AppConstants.minInterests} interests.',
          ),
        ),
      );
      return;
    }

    final ok = await ref
        .read(localProfileControllerProvider.notifier)
        .updateInterests(
          interests: _interests.toList(),
          contentPreferences: _prefs.toList(),
        );
    if (ok && mounted) {
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ref.read(localProfileControllerProvider).error ??
                'Could not save interests.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(appUserStreamProvider).valueOrNull;
    final saving = ref.watch(localProfileControllerProvider).isLoading;
    if (!_loaded && user != null) {
      _loaded = true;
      _interests.addAll(user.interests);
      _prefs.addAll(user.contentPreferences);
    }
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Interests & taste')),
      body: AmbientBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Interests (${_interests.length}/${AppConstants.maxInterests})',
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AppConstants.interestsCatalog.map((item) {
                          return InterestChip(
                            label: item,
                            selected: _interests.contains(item),
                            onTap: () => setState(() {
                              if (_interests.contains(item)) {
                                _interests.remove(item);
                              } else if (_interests.length <
                                  AppConstants.maxInterests) {
                                _interests.add(item);
                              }
                            }),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                      Text('Content preferences', style: textTheme.titleLarge),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AppConstants.contentPreferencesCatalog.map((
                          pref,
                        ) {
                          return InterestChip(
                            label: pref,
                            selected: _prefs.contains(pref),
                            onTap: () => setState(() {
                              if (_prefs.contains(pref)) {
                                _prefs.remove(pref);
                              } else {
                                _prefs.add(pref);
                              }
                            }),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: PrimaryButton(
                  label: 'Save changes',
                  isLoading: saving,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
