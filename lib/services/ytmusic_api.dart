import 'package:dart_ytmusic_api/dart_ytmusic_api.dart';
import '../models/song_model.dart';

class YtMusicApi {
  static final YTMusic _ytmusic = YTMusic();
  static Future<void>? _initFuture;

  static Future<void> _ensureInitialized() {
    if (_ytmusic.hasInitialized) return Future.value();
    return _initFuture ??= _ytmusic
        .initialize(gl: 'ID', hl: 'en')
        .timeout(const Duration(seconds: 20))
        .then((_) {})
        .catchError((Object error) {
      _initFuture = null;
      throw error;
    });
  }

  static Future<List<Song>> tracks({String search = '', Album? album}) async {
    await _ensureInitialized();

    if (album != null) {
      return _albumTracks(album);
    }

    final query = search.trim().isEmpty ? 'Top Hits Indonesia' : search.trim();
    final results = await _ytmusic
        .searchSongs(query)
        .timeout(const Duration(seconds: 20));
    return results
        .where((s) => s.videoId.isNotEmpty)
        .map(Song.fromYtSong)
        .toList();
  }

  static Future<List<Song>> artistTracks(String artistName,
      {int limit = 6}) async {
    await _ensureInitialized();
    final trimmed = artistName.trim();
    if (trimmed.isEmpty) return tracks();

    final results = await _ytmusic
        .searchSongs(trimmed)
        .timeout(const Duration(seconds: 20));

    final mapped = results
        .where((s) => s.videoId.isNotEmpty)
        .map(Song.fromYtSong)
        .toList();

    final lower = trimmed.toLowerCase();
    // Strict artist matching so songs whose title happens to match artist name are excluded
    final matched = mapped.where((s) {
      final a = s.artistName.toLowerCase();
      return a.contains(lower);
    }).toList();

    final finalList = matched.isNotEmpty ? matched : mapped;
    return finalList.take(limit).toList();
  }

  static Future<String?> getArtistImageUrl(String artistName) async {
    try {
      await _ensureInitialized();
      final artists = await _ytmusic
          .searchArtists(artistName.trim())
          .timeout(const Duration(seconds: 10));
      if (artists.isNotEmpty && artists.first.thumbnails.isNotEmpty) {
        return artists.first.thumbnails.last.url;
      }
    } catch (_) {}
    return null;
  }

  static Future<List<Song>> _albumTracks(Album album) async {
    if (album.id.isNotEmpty) {
      try {
        final full = await _ytmusic
            .getAlbum(album.id)
            .timeout(const Duration(seconds: 20));
        final mapped = full.songs
            .where((s) => s.videoId.isNotEmpty)
            .map((s) => Song.fromYtSong(s, album: album))
            .toList();
        if (mapped.isNotEmpty) return mapped;
      } catch (_) {
        // Lanjut ke fallback playlist album jika getAlbum gagal
      }
    }

    if (album.playlistId.isNotEmpty) {
      try {
        final videos = await _ytmusic
            .getPlaylistVideos(album.playlistId)
            .timeout(const Duration(seconds: 20));
        final mapped = videos
            .where((v) => v.videoId.isNotEmpty)
            .map((v) => Song.fromYtVideo(v, album: album))
            .toList();
        if (mapped.isNotEmpty) return mapped;
      } catch (_) {
        // Lanjut ke fallback pencarian
      }
    }

    final fallbackQuery = '${album.albumName} ${album.artistName}'.trim();
    final fallback = await _ytmusic
        .searchSongs(fallbackQuery)
        .timeout(const Duration(seconds: 20));
    return fallback
        .where((s) => s.videoId.isNotEmpty)
        .map((s) => Song.fromYtSong(s, album: album))
        .toList();
  }

  static Future<List<Album>> searchAlbums(String query) async {
    await _ensureInitialized();
    final q = query.trim().isEmpty ? 'Album Pop Indonesia' : query.trim();
    final results = await _ytmusic
        .searchAlbums(q)
        .timeout(const Duration(seconds: 20));
    return results
        .where((a) => a.albumId.isNotEmpty)
        .map(Album.fromYtAlbum)
        .toList();
  }

  static Future<List<Album>> albumsFromSongs(List<Song> songs) async {
    final seen = <String>{};
    final albums = <Album>[];
    for (final song in songs) {
      if (song.albumId.isEmpty || !seen.add(song.albumId)) continue;
      albums.add(Album(
        id: song.albumId,
        albumName:
            song.albumName.isNotEmpty ? song.albumName : song.trackName,
        artistName: song.artistName,
        artworkUrl: song.artworkUrl,
      ));
      if (albums.length >= 12) break;
    }

    if (albums.length >= 6) return albums;

    try {
      final extra = await searchAlbums('Album Pop Indonesia');
      for (final album in extra) {
        if (seen.add(album.id)) {
          albums.add(album);
          if (albums.length >= 12) break;
        }
      }
    } catch (_) {
      // Gunakan album yang sudah terkumpul dari daftar lagu
    }
    return albums;
  }

  static Future<String?> getYtLyrics(String videoId) async {
    if (videoId.isEmpty) return null;
    try {
      await _ensureInitialized();
      final text = await _ytmusic
          .getLyrics(videoId)
          .timeout(const Duration(seconds: 12));
      final trimmed = text?.trim() ?? '';
      return trimmed.isEmpty ? null : trimmed;
    } catch (_) {
      return null;
    }
  }

  static Future<List<Song>> upNextSongs(String videoId,
      {int limit = 8}) async {
    if (videoId.isEmpty) return const [];
    try {
      await _ensureInitialized();
      final items = await _ytmusic
          .getUpNexts(videoId)
          .timeout(const Duration(seconds: 12));
      return items
          .where((e) => e.videoId.isNotEmpty)
          .map(Song.fromUpNext)
          .take(limit)
          .toList();
    } catch (_) {
      return const [];
    }
  }
}
