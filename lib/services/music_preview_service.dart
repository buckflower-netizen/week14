import 'dart:convert';

import 'package:http/http.dart' as http;

/// Fetches 30-second audio preview URLs using the public iTunes Search API.
class MusicPreviewService {
  MusicPreviewService._();

  static final Map<String, String?> _cache = {};

  /// Searches iTunes for [songTitle] by [artist] and returns a 30-second
  /// `previewUrl`, or `null` if unavailable.
  static Future<String?> fetchPreviewUrl({
    required String songTitle,
    required String artist,
  }) async {
    final key = '${songTitle.trim()}|${artist.trim()}';
    if (_cache.containsKey(key)) {
      return _cache[key];
    }

    final cleanArtist = artist.replaceAll(RegExp(r'\s*\([^)]*\)'), '').trim();
    final query = '$songTitle $cleanArtist'.trim();
    final uri = Uri.https('itunes.apple.com', '/search', {
      'term': query,
      'media': 'music',
      'entity': 'song',
      'country': 'KR',
      'limit': '5',
    });

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 6));
      if (response.statusCode != 200) {
        _cache[key] = null;
        return null;
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        _cache[key] = null;
        return null;
      }

      final results = decoded['results'];
      if (results is! List) {
        _cache[key] = null;
        return null;
      }

      for (final item in results) {
        if (item is Map<String, dynamic>) {
          final url = item['previewUrl'];
          if (url is String && url.isNotEmpty) {
            _cache[key] = url;
            return url;
          }
        }
      }
    } catch (_) {
      return null;
    }

    _cache[key] = null;
    return null;
  }
}
