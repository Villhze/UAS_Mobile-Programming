import 'package:flutter/foundation.dart';
import 'song_model.dart';

class UserPlaylist {
  final String id;
  String name;
  final List<Song> songs;

  UserPlaylist({
    required this.id,
    required this.name,
    List<Song>? songs,
  }) : songs = songs ?? [];
}

class PlaylistManager extends ChangeNotifier {
  final Map<String, List<UserPlaylist>> _playlistsByUser = {};
  String _activeAccountKey = 'guest';

  List<UserPlaylist> get _currentPlaylists => _playlistsByUser.putIfAbsent(
        _activeAccountKey,
        () => [UserPlaylist(id: 'default', name: 'Favoritku')],
      );

  List<UserPlaylist> get playlists => List.unmodifiable(_currentPlaylists);

  List<Song> get playlist => _currentPlaylists.isEmpty
      ? const []
      : List.unmodifiable(_currentPlaylists.first.songs);

  void setActiveAccount(String? email) {
    final nextKey = (email ?? '').trim().toLowerCase();
    final key = nextKey.isEmpty ? 'guest' : nextKey;
    if (_activeAccountKey == key) return;
    _activeAccountKey = key;
    notifyListeners();
  }

  bool containsSong(Song song) {
    return _currentPlaylists.any((p) => p.songs.any((s) => s.id == song.id));
  }

  bool isSongInPlaylist(String playlistId, Song song) {
    final target =
        _currentPlaylists.where((p) => p.id == playlistId).firstOrNull;
    if (target == null) return false;
    return target.songs.any((s) => s.id == song.id);
  }

  UserPlaylist createPlaylist(String name) {
    final trimmed = name.trim();
    final finalName = trimmed.isEmpty ? 'Playlist Baru' : trimmed;
    final created = UserPlaylist(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: finalName,
    );
    _currentPlaylists.add(created);
    notifyListeners();
    return created;
  }

  void renamePlaylist(String playlistId, String newName) {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final target =
        _currentPlaylists.where((p) => p.id == playlistId).firstOrNull;
    if (target == null) return;
    target.name = trimmed;
    notifyListeners();
  }

  void deletePlaylist(String playlistId) {
    _currentPlaylists.removeWhere((p) => p.id == playlistId);
    notifyListeners();
  }

  void addSong(Song song) {
    if (_currentPlaylists.isEmpty) {
      createPlaylist('Favoritku');
    }
    addSongToPlaylist(_currentPlaylists.first.id, song);
  }

  void addSongToPlaylist(String playlistId, Song song) {
    final target =
        _currentPlaylists.where((p) => p.id == playlistId).firstOrNull;
    if (target == null) return;
    if (!target.songs.any((s) => s.id == song.id)) {
      target.songs.add(song);
      notifyListeners();
    }
  }

  void removeSong(Song song) {
    for (final p in _currentPlaylists) {
      p.songs.removeWhere((s) => s.id == song.id);
    }
    notifyListeners();
  }

  void removeSongFromPlaylist(String playlistId, Song song) {
    final target =
        _currentPlaylists.where((p) => p.id == playlistId).firstOrNull;
    if (target == null) return;
    target.songs.removeWhere((s) => s.id == song.id);
    notifyListeners();
  }
}
