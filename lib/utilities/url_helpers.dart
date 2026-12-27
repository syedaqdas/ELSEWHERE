import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

abstract final class UrlHelpers {
  static String extractDomain(String rawUrl) {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || uri.host.isEmpty) return rawUrl;
    return uri.host.replaceFirst(RegExp(r'^www\.'), '');
  }

  static bool isMusicPlatform(String rawUrl) {
    final host = extractDomain(rawUrl).toLowerCase();
    return host.contains('spotify') ||
        host.contains('music.apple') ||
        host.contains('music.youtube') ||
        host.contains('youtu') ||
        host.contains('soundcloud') ||
        host.contains('bandcamp') ||
        host.contains('tidal');
  }

  static String platformLabel(String rawUrl) {
    final host = extractDomain(rawUrl).toLowerCase();
    if (host.contains('spotify')) return 'Spotify';
    if (host.contains('music.apple')) return 'Apple Music';
    if (host.contains('music.youtube')) return 'YouTube Music';
    if (host.contains('youtu')) return 'YouTube';
    if (host.contains('soundcloud')) return 'SoundCloud';
    if (host.contains('bandcamp')) return 'Bandcamp';
    if (host.contains('letterboxd')) return 'Letterboxd';
    if (host.contains('goodreads')) return 'Goodreads';
    if (host.contains('imdb')) return 'IMDb';
    if (host.contains('maps.google') || host.contains('goo.gl/maps')) {
      return 'Google Maps';
    }
    if (host.contains('instagram')) return 'Instagram';
    if (host.contains('reddit')) return 'Reddit';
    if (host.contains('substack')) return 'Substack';
    return extractDomain(rawUrl);
  }

  /// Launches strictly HTTPS URLs in an external browser/app with honest error feedback.
  static Future<bool> openExternal(BuildContext context, String rawUrl) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Only valid https:// links can be opened safely.'),
          ),
        );
      }
      return false;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open ${extractDomain(rawUrl)}.')),
        );
      }
      return launched;
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No app available to open this link.')),
        );
      }
      return false;
    }
  }
}
