import 'package:flutter/foundation.dart';
import 'song_model.dart';

class LikeManager extends ChangeNotifier {
  final Map<String, List<Song>> _likesByUser = {};
  String _activeAccountKey = 'guest';

  List<Song> get _currentList =>
      _likesByUser.putIfAbsent(_activeAccountKey, () => []);

  List<Song> get likedSongs => List.unmodifiable(_currentList);

  void setActiveAccount(String? email) {
    final nextKey = (email ?? '').trim().toLowerCase();
    final key = nextKey.isEmpty ? 'guest' : nextKey;
    if (_activeAccountKey == key) return;
    _activeAccountKey = key;
    notifyListeners();
  }

  bool isLiked(Song song) {
    return _currentList.any((s) => s.id == song.id);
  }

  void toggleLike(Song song) {
    final list = _currentList;
    if (isLiked(song)) {
      list.removeWhere((s) => s.id == song.id);
    } else {
      list.add(song);
    }
    notifyListeners();
  }
}
