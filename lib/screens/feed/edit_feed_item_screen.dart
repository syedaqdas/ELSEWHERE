import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/feed_item.dart';
import '../../providers/feed_provider.dart';
import '../../theme/elsewhere_colors.dart';
import '../../utilities/validators.dart';
import '../../widgets/ambient_backdrop.dart';
import '../../widgets/feed_item_card.dart';
import '../../widgets/link_preview_tile.dart';
import '../../widgets/primary_button.dart';

class EditFeedItemScreen extends ConsumerStatefulWidget {
  const EditFeedItemScreen({super.key, this.existingItem});

  final FeedItem? existingItem;

  @override
  ConsumerState<EditFeedItemScreen> createState() => _EditFeedItemScreenState();
}

class _EditFeedItemScreenState extends ConsumerState<EditFeedItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late FeedItemType _type = widget.existingItem?.type ?? FeedItemType.text;
  late final TextEditingController _titleController = TextEditingController(
    text: widget.existingItem?.title ?? '',
  );
  late final TextEditingController _bodyController = TextEditingController(
    text: widget.existingItem?.body ?? '',
  );
  late final TextEditingController _imageController = TextEditingController(
    text: widget.existingItem?.imageUrl ?? '',
  );
  late final TextEditingController _linkController = TextEditingController(
    text: widget.existingItem?.linkUrl ?? '',
  );
  late final TextEditingController _tagController = TextEditingController(
    text: widget.existingItem?.tag ?? '',
  );

  bool get _isEditing => widget.existingItem != null;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _imageController.dispose();
    _linkController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final notifier = ref.read(feedControllerProvider.notifier);

    bool ok;
    if (_isEditing) {
      final updated = widget.existingItem!.copyWith(
        type: _type,
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        imageUrl: _imageController.text.trim().isEmpty
            ? null
            : _imageController.text.trim(),
        clearImageUrl: _imageController.text.trim().isEmpty,
        linkUrl: _linkController.text.trim().isEmpty
            ? null
            : _linkController.text.trim(),
        clearLinkUrl: _linkController.text.trim().isEmpty,
        tag: _tagController.text.trim().isEmpty
            ? null
            : _tagController.text.trim(),
        clearTag: _tagController.text.trim().isEmpty,
        updatedAt: DateTime.now().toUtc(),
      );
      ok = await notifier.updateItem(updated);
    } else {
      ok = await notifier.addItem(
        type: _type,
        title: _titleController.text,
        body: _bodyController.text,
        imageUrl: _imageController.text,
        linkUrl: _linkController.text,
        tag: _tagController.text,
      );
    }

    if (ok && mounted) {
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ref.read(feedControllerProvider).error ?? 'Could not save card.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(feedControllerProvider).isBusy;
    final textTheme = Theme.of(context).textTheme;

    final previewItem = FeedItem(
      id: 'preview',
      ownerUid: 'me',
      type: _type,
      title: _titleController.text.trim().isEmpty
          ? 'Your card headline'
          : _titleController.text.trim(),
      body: _bodyController.text.trim(),
      imageUrl: _imageController.text.trim().isEmpty
          ? null
          : _imageController.text.trim(),
      linkUrl: _linkController.text.trim().isEmpty
          ? null
          : _linkController.text.trim(),
      tag: _tagController.text.trim().isEmpty
          ? null
          : _tagController.text.trim(),
      orderIndex: 0,
      createdAt: DateTime.now().toUtc(),
      updatedAt: DateTime.now().toUtc(),
    );

    final showImageUrl =
        _type == FeedItemType.meme ||
        _type == FeedItemType.local ||
        _type == FeedItemType.movie ||
        _type == FeedItemType.book;
    final requireImageUrl = _type == FeedItemType.meme;
    final requireLinkUrl = _type == FeedItemType.music;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit card' : 'New card')),
      body: AmbientBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Form(
              key: _formKey,
              onChanged: () => setState(() {}),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Card type', style: textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: FeedItemType.values.map((t) {
                      final selected = t == _type;
                      final accent = feedTypeColor(t);
                      return ChoiceChip(
                        avatar: Icon(
                          feedTypeIcon(t),
                          size: 16,
                          color: selected
                              ? accent
                              : ElsewhereColors.textSecondary,
                        ),
                        label: Text(t.label),
                        selected: selected,
                        selectedColor: accent.withValues(alpha: 0.16),
                        side: BorderSide(
                          color: selected ? accent : ElsewhereColors.border,
                        ),
                        onSelected: (_) => setState(() => _type = t),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  Text(_type.description, style: textTheme.bodySmall),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _titleController,
                    maxLength: 100,
                    validator: (v) => Validators.requiredText(
                      v,
                      label: 'Title',
                      minLength: 2,
                      maxLength: 100,
                    ),
                    decoration: InputDecoration(labelText: _titleHint(_type)),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _bodyController,
                    maxLines: 4,
                    maxLength: 1000,
                    decoration: InputDecoration(
                      labelText: 'Note / context',
                      hintText: _bodyHint(_type),
                    ),
                  ),
                  if (showImageUrl) ...[
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _imageController,
                      keyboardType: TextInputType.url,
                      validator: (v) =>
                          Validators.imageUrl(v, required: requireImageUrl),
                      decoration: InputDecoration(
                        labelText: requireImageUrl
                            ? 'Image URL (https://)'
                            : 'Optional image URL (https://)',
                        hintText: 'https://i.imgur.com/...',
                        prefixIcon: const Icon(Icons.image_outlined),
                        helperText:
                            'External HTTPS image URL (loads when online).',
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _linkController,
                    keyboardType: TextInputType.url,
                    validator: (v) =>
                        Validators.httpsUrl(v, required: requireLinkUrl),
                    decoration: InputDecoration(
                      labelText: requireLinkUrl
                          ? 'Music link (https://)'
                          : 'Optional external link (https://)',
                      hintText: requireLinkUrl
                          ? 'https://open.spotify.com/track/...'
                          : 'https://...',
                      prefixIcon: const Icon(Icons.link_rounded),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _tagController,
                    maxLength: 24,
                    decoration: const InputDecoration(
                      labelText: 'Tag (optional)',
                      hintText: 'midnight, nostalgia, indie…',
                      prefixIcon: Icon(Icons.tag_rounded),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text('Live preview', style: textTheme.labelMedium),
                  const SizedBox(height: 10),
                  FeedItemCard(item: previewItem),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: _isEditing ? 'Save changes' : 'Add to my feed',
                    isLoading: busy,
                    icon: Icons.check_rounded,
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

  String _titleHint(FeedItemType type) {
    switch (type) {
      case FeedItemType.text:
        return 'Headline or thought';
      case FeedItemType.meme:
        return 'Meme caption';
      case FeedItemType.music:
        return 'Song — Artist';
      case FeedItemType.book:
        return 'Book title — Author';
      case FeedItemType.movie:
        return 'Movie or series title';
      case FeedItemType.local:
        return 'Place or ritual name';
      case FeedItemType.interest:
        return 'Interest or obsession';
    }
  }

  String _bodyHint(FeedItemType type) {
    switch (type) {
      case FeedItemType.text:
        return 'Write something honest a stranger might relate to…';
      case FeedItemType.meme:
        return 'Why this image lives rent-free in your head…';
      case FeedItemType.music:
        return 'When to play it (e.g. bus ride after rain)…';
      case FeedItemType.book:
        return 'Favorite line or why it changed how you think…';
      case FeedItemType.movie:
        return 'No spoilers — just the feeling it leaves behind…';
      case FeedItemType.local:
        return 'Describe the smell, sound, or time of day (no exact address)…';
      case FeedItemType.interest:
        return 'What dragged you down this rabbit hole?';
    }
  }
}
