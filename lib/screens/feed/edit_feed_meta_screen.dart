import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/feed_provider.dart';
import '../../theme/elsewhere_colors.dart';
import '../../utilities/constants.dart';
import '../../utilities/validators.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/primary_button.dart';

class EditFeedMetaScreen extends ConsumerStatefulWidget {
  const EditFeedMetaScreen({super.key});

  @override
  ConsumerState<EditFeedMetaScreen> createState() => _EditFeedMetaScreenState();
}

class _EditFeedMetaScreenState extends ConsumerState<EditFeedMetaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bioController = TextEditingController();
  final _regionController = TextEditingController();
  String _moodTag = AppConstants.moodTags.first;
  bool _loaded = false;

  @override
  void dispose() {
    _titleController.dispose();
    _bioController.dispose();
    _regionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref
        .read(feedControllerProvider.notifier)
        .updateMetadata(
          title: _titleController.text,
          bio: _bioController.text,
          moodTag: _moodTag,
          regionHint: _regionController.text,
        );
    if (ok && mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(myFeedMetadataProvider).valueOrNull;
    final busy = ref.watch(feedControllerProvider).isBusy;

    if (!_loaded && feed != null) {
      _loaded = true;
      _titleController.text = feed.title;
      _bioController.text = feed.bio;
      _regionController.text = feed.regionHint ?? '';
      _moodTag = AppConstants.moodTags.contains(feed.moodTag)
          ? feed.moodTag
          : AppConstants.moodTags.first;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Feed identity')),
      body: AmbientBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Keep it anonymous — describe your vibe, never your real name or phone number.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 22),
                  TextFormField(
                    controller: _titleController,
                    maxLength: 60,
                    validator: (v) => Validators.requiredText(
                      v,
                      label: 'Feed title',
                      minLength: 2,
                      maxLength: 60,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Feed title',
                      hintText: 'Rainy balconies & 2 AM playlists',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _bioController,
                    maxLines: 3,
                    maxLength: 240,
                    decoration: const InputDecoration(
                      labelText: 'Short intro',
                      hintText: 'Three lines about what your week feels like…',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _regionController,
                    maxLength: 40,
                    decoration: const InputDecoration(
                      labelText: 'Broad vibe / region hint (optional)',
                      hintText: 'e.g. Coastal town, South India, Hill station',
                      helperText:
                          'Never enter your exact address or neighborhood.',
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Current mood',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AppConstants.moodTags.map((mood) {
                      final selected = mood == _moodTag;
                      return ChoiceChip(
                        label: Text(mood),
                        selected: selected,
                        selectedColor: ElsewhereColors.violetWash,
                        side: BorderSide(
                          color: selected
                              ? ElsewhereColors.lavender
                              : ElsewhereColors.border,
                        ),
                        onSelected: (_) => setState(() => _moodTag = mood),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 28),
                  PrimaryButton(
                    label: 'Save header',
                    isLoading: busy,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
