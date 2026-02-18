import 'dart:convert';
import 'package:http/http.dart' as http;

/// Track data from Audius API. Matches what the audio handler expects.
/// Includes profile (cover), song name, and singer name.
class MusicTrack {
  const MusicTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.previewUrl,
    this.coverUrl,
  });

  final String id;
  final String title;
  final String artist;
  final String previewUrl;
  final String? coverUrl;

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'artist': artist,
        'url': previewUrl,
        'artUri': coverUrl,
      };
}

/// Fetches songs from Audius discovery provider (no user/API key required).
class MusicApiService {
  static const _base = 'https://discoveryprovider.audius.co/v1';

  /// Fetch trending tracks. No auth required.
  /// GET https://discoveryprovider.audius.co/v1/tracks/trending?limit=10
  static Future<List<MusicTrack>> getTracks({int limit = 25}) async {
    final uri = Uri.parse('$_base/tracks/trending').replace(
      queryParameters: {'limit': limit.toString()},
    );
    final response = await http.get(uri);
    if (response.statusCode != 200) return [];
    return _parseTracks(response.body);
  }

  /// Search tracks by name or artist. No auth required.
  /// GET https://discoveryprovider.audius.co/v1/tracks/search?query=...&limit=5
  static Future<List<MusicTrack>> search(String query, {int limit = 25}) async {
    final uri = Uri.parse('$_base/tracks/search').replace(
      queryParameters: {
        'query': query.trim(),
        'limit': limit.toString(),
      },
    );
    final response = await http.get(uri);
    if (response.statusCode != 200) return [];
    return _parseTracks(response.body);
  }

  static List<MusicTrack> _parseTracks(String jsonBody) {
    try {
      final decoded = jsonDecode(jsonBody);
      // Discovery provider responses are typically: { "data": [ ... ] }
      // but we also accept a plain list or other wrappers.
      List<dynamic> list;
      if (decoded is List) {
        list = decoded;
      } else if (decoded is Map<String, dynamic>) {
        final data = decoded['data'];
        if (data is List) {
          list = data;
        } else {
          // Fallback for other wrappers (rare)
          list = decoded['results'] as List<dynamic>? ?? [];
        }
      } else {
        return [];
      }

      final tracks = <MusicTrack>[];
      for (final e in list) {
        final map = e as Map<String, dynamic>;
        // Audius discovery provider track structure (as per your sample):
        // id (string), title (string), user.name (artist), artwork.{sizes}, stream.url
        final trackId = map['id']?.toString() ?? map['track_id']?.toString() ?? '';
        if (trackId.isEmpty) continue;

        final stream = map['stream'] as Map<String, dynamic>?;
        final streamUrl = (stream?['url'] as String?) ?? (map['stream_url'] as String?);
        if (streamUrl == null || streamUrl.isEmpty) continue;

        // Artist name from nested user object
        final user = map['user'] as Map<String, dynamic>?;
        final artistName =
            (user?['name'] as String?) ?? (user?['handle'] as String?) ?? 'Unknown Artist';

        // Cover art from artwork object (prefer larger sizes)
        final artwork = map['artwork'] as Map<String, dynamic>?;
        String? coverUrl;
        if (artwork != null) {
          coverUrl = (artwork['1000x1000'] as String?) ??
              (artwork['480x480'] as String?) ??
              (artwork['150x150'] as String?);
        }

        tracks.add(MusicTrack(
          id: trackId,
          title: (map['title'] as String?) ??
              (map['name'] as String?) ??
              'Unknown',
          artist: artistName,
          previewUrl: streamUrl,
          coverUrl: coverUrl,
        ));
      }
      return tracks;
    } catch (e) {
      return [];
    }
  }
}
