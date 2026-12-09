import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/song_model.dart';
import 'ytmusic_api.dart';

class LyricLine {
  final Duration time;
  final String text;
  const LyricLine({required this.time, required this.text});
}

class LyricsResult {
  final String plainText;
  final List<LyricLine> syncedLines;
  const LyricsResult({required this.plainText, this.syncedLines = const []});

  bool get isSynced => syncedLines.isNotEmpty;
}

class LyricsApi {
  static const Map<String, String> _headers = {
    'User-Agent': 'Dimusic/1.0 (Flutter Music App)',
  };

  static String _primaryArtist(String artistName) {
    final first = artistName.split(RegExp(r'\s*(?:,|&|feat\.?|ft\.?)\s*',
        caseSensitive: false))[0];
    return first.trim();
  }

  static String _cleanTitle(String title) {
    return title
        .replaceAll(RegExp(r'\s*[\(\[].*?[\)\]]'), '')
        .replaceAll(
            RegExp(r'\s*-\s*(?:single|remaster(?:ed)?|title track).*$',
                caseSensitive: false),
            '')
        .trim();
  }

  static Future<String?> find(Song song) async {
    final rich = await findRich(song);
    return rich?.plainText;
  }

  static Future<LyricsResult?> findRich(Song song) async {
    if (song.trackName.trim().isEmpty) return null;

    final primaryArtist = _primaryArtist(song.artistName);
    final cleanedTitle = _cleanTitle(song.trackName);

    // 1. Cari presisi di LRCLIB (artist_name + track_name)
    if (primaryArtist.isNotEmpty) {
      final exactRows = await _searchLrclib({
        'artist_name': primaryArtist,
        'track_name': cleanedTitle.isNotEmpty ? cleanedTitle : song.trackName,
      });
      final matched = matchRich(song, exactRows);
      if (matched != null) return matched;
    }

    // 2. Pencarian umum di LRCLIB (q)
    final query = [
      if (cleanedTitle.isNotEmpty) cleanedTitle else song.trackName,
      if (primaryArtist.isNotEmpty) primaryArtist,
    ].join(' ');
    final broadRows = await _searchLrclib({'q': query});
    final broadMatch = matchRich(song, broadRows);
    if (broadMatch != null) return broadMatch;

    // 3. Fallback ke lirik bawaan YouTube Music (dart_ytmusic_api)
    final ytLyrics = await YtMusicApi.getYtLyrics(song.id);
    if (ytLyrics != null) return LyricsResult(plainText: ytLyrics);

    // 4. Fallback terakhir ke Lyrics.ovh
    if (primaryArtist.isNotEmpty) {
      final ovh = await _searchLyricsOvh(
        primaryArtist,
        cleanedTitle.isNotEmpty ? cleanedTitle : song.trackName,
      );
      if (ovh != null) return LyricsResult(plainText: ovh);
    }

    return null;
  }

  static Future<List<Map<String, dynamic>>> _searchLrclib(
      Map<String, String> params) async {
    try {
      final uri = Uri.https('lrclib.net', '/api/search', params);
      final response = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) return const [];
      final rows = jsonDecode(utf8.decode(response.bodyBytes));
      if (rows is! List) return const [];
      return rows.whereType<Map<String, dynamic>>().toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<String?> _searchLyricsOvh(String artist, String title) async {
    try {
      final uri = Uri.https(
        'api.lyrics.ovh',
        '/v1/${Uri.encodeComponent(artist)}/${Uri.encodeComponent(title)}',
      );
      final response = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is! Map<String, dynamic>) return null;
      final lyrics = (body['lyrics'] as String? ?? '').trim();
      return lyrics.isEmpty ? null : lyrics;
    } catch (_) {
      return null;
    }
  }

  static List<LyricLine> _parseSyncedLyrics(String raw) {
    final lines = <LyricLine>[];
    final tagRegex = RegExp(r'\[(\d+):(\d+)(?:\.(\d+))?\]');
    for (final rawLine in raw.split('\n')) {
      final matches = tagRegex.allMatches(rawLine).toList();
      if (matches.isEmpty) continue;
      final text = rawLine.replaceAll(tagRegex, '').trim();
      for (final m in matches) {
        final min = int.tryParse(m.group(1) ?? '0') ?? 0;
        final sec = int.tryParse(m.group(2) ?? '0') ?? 0;
        final fracStr = m.group(3) ?? '0';
        final millis = fracStr.length == 2
            ? (int.tryParse(fracStr) ?? 0) * 10
            : fracStr.length >= 3
                ? int.tryParse(fracStr.substring(0, 3)) ?? 0
                : (int.tryParse(fracStr) ?? 0) * 100;
        lines.add(LyricLine(
          time: Duration(minutes: min, seconds: sec, milliseconds: millis),
          text: text.isEmpty ? '♪' : text,
        ));
      }
    }
    lines.sort((a, b) => a.time.compareTo(b.time));
    return lines;
  }

  static LyricsResult? _extractRich(Map<String, dynamic> row) {
    if (row['instrumental'] == true) {
      return const LyricsResult(plainText: 'Instrumental');
    }
    final rawSynced = (row['syncedLyrics'] as String? ?? '').trim();
    final syncedLines =
        rawSynced.isNotEmpty ? _parseSyncedLyrics(rawSynced) : <LyricLine>[];

    final plain = (row['plainLyrics'] as String? ?? '').trim();
    if (plain.isNotEmpty) {
      return LyricsResult(plainText: plain, syncedLines: syncedLines);
    }
    final stripped =
        rawSynced.replaceAll(RegExp(r'\[\d+:\d+(?:\.\d+)?\]\s*'), '').trim();
    if (stripped.isNotEmpty) {
      return LyricsResult(plainText: stripped, syncedLines: syncedLines);
    }
    return null;
  }

  static String? match(Song song, Iterable<Map<String, dynamic>> rows) {
    return matchRich(song, rows)?.plainText;
  }

  static LyricsResult? matchRich(
      Song song, Iterable<Map<String, dynamic>> rows) {
    String normalize(dynamic value) =>
        (value ?? '').toString().trim().toLowerCase();

    final songArtist = normalize(song.artistName);
    final songPrimaryArtist = normalize(_primaryArtist(song.artistName));
    final songTrack = normalize(song.trackName);
    final songCleanTrack = normalize(_cleanTitle(song.trackName));
    final songAlbum = normalize(song.albumName);

    final rowList = rows.toList();

    bool durationMatches(Map<String, dynamic> row, int toleranceSeconds) {
      if (song.duration == Duration.zero) return true;
      final rowDuration = (row['duration'] as num?)?.toInt() ?? 0;
      if (rowDuration == 0) return true;
      return (rowDuration - song.duration.inSeconds).abs() <= toleranceSeconds;
    }

    // Tahap 1: Pencocokan ketat
    final strict = rowList.where((row) {
      final rArtist = normalize(row['artistName']);
      final rTrack = normalize(row['trackName']);
      return (rArtist == songArtist ||
              (songPrimaryArtist.isNotEmpty && rArtist == songPrimaryArtist)) &&
          rTrack == songTrack &&
          durationMatches(row, 3);
    }).toList();

    if (songAlbum.isNotEmpty) {
      strict.sort((a, b) {
        int rank(Map<String, dynamic> row) =>
            normalize(row['albumName']) == songAlbum ? 0 : 1;
        return rank(a).compareTo(rank(b));
      });
    }

    for (final row in strict) {
      final result = _extractRich(row);
      if (result != null) return result;
    }

    // Tahap 2: Pencocokan fleksibel
    final relaxed = rowList.where((row) {
      final rArtist = normalize(row['artistName']);
      final rTrack = normalize(_cleanTitle((row['trackName'] ?? '').toString()));
      final artistMatch = songPrimaryArtist.isEmpty ||
          rArtist.contains(songPrimaryArtist) ||
          songArtist.contains(rArtist);
      final trackMatch = songCleanTrack.isNotEmpty &&
          (rTrack == songCleanTrack ||
              rTrack.contains(songCleanTrack) ||
              songCleanTrack.contains(rTrack));
      return artistMatch && trackMatch && durationMatches(row, 15);
    }).toList();

    if (song.duration > Duration.zero) {
      relaxed.sort((a, b) {
        final diffA =
            (((a['duration'] as num?)?.toInt() ?? 0) - song.duration.inSeconds)
                .abs();
        final diffB =
            (((b['duration'] as num?)?.toInt() ?? 0) - song.duration.inSeconds)
                .abs();
        return diffA.compareTo(diffB);
      });
    }

    for (final row in relaxed) {
      final result = _extractRich(row);
      if (result != null) return result;
    }

    return null;
  }
}
