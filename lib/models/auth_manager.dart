import 'package:flutter/foundation.dart';

class AppUser {
  final String name;
  final String email;
  final String password;
  List<String> favoriteArtists;

  AppUser({
    required this.name,
    required this.email,
    required this.password,
    required this.favoriteArtists,
  });
}

class AuthManager extends ChangeNotifier {
  static const List<String> defaultArtists = [
    'Taylor Swift',
    'LANY',
    'Lyodra',
    'Tulus',
  ];

  final List<AppUser> _users = [
    AppUser(
      name: 'Dimas',
      email: 'dimas@dimusic.id',
      password: '123456',
      favoriteArtists: ['Taylor Swift', 'LANY', 'Lyodra', 'Tulus'],
    ),
  ];

  AppUser? _currentUser;
  bool _isGuest = false;
  bool _needsTasteSetup = false;
  List<String> _guestArtists = List.of(defaultArtists);
  String? _error;

  AppUser? get currentUser => _currentUser;
  bool get isGuest => _isGuest;
  bool get isAuthenticated => _currentUser != null || _isGuest;
  bool get needsTasteSetup => _currentUser != null && _needsTasteSetup;
  String? get error => _error;

  String get displayName =>
      _currentUser?.name ?? (_isGuest ? 'Guest' : 'Pendengar Dimusic');
  String get firstName => displayName.split(' ').first;
  String get email =>
      _currentUser?.email ?? (_isGuest ? 'Mode Tamu (Guest)' : '');
  List<String> get favoriteArtists {
    if (_isGuest) return List.unmodifiable(_guestArtists);
    final list = _currentUser?.favoriteArtists;
    if (list == null || list.isEmpty) return defaultArtists;
    return List.unmodifiable(list);
  }

  bool signIn(String emailInput, String passwordInput) {
    final normalizedEmail = emailInput.trim().toLowerCase();
    final password = passwordInput;

    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      _error = 'Masukkan alamat email yang valid.';
      notifyListeners();
      return false;
    }
    if (password.isEmpty) {
      _error = 'Password tidak boleh kosong.';
      notifyListeners();
      return false;
    }

    final found = _users
        .where((u) => u.email.toLowerCase() == normalizedEmail)
        .firstOrNull;
    if (found == null || found.password != password) {
      _error = 'Email atau password salah.';
      notifyListeners();
      return false;
    }

    _currentUser = found;
    _isGuest = false;
    _needsTasteSetup = found.favoriteArtists.isEmpty;
    _error = null;
    notifyListeners();
    return true;
  }

  bool register(String nameInput, String emailInput, String passwordInput) {
    final name = nameInput.trim();
    final normalizedEmail = emailInput.trim().toLowerCase();
    final password = passwordInput;

    if (name.length < 2) {
      _error = 'Nama minimal 2 karakter.';
      notifyListeners();
      return false;
    }
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      _error = 'Masukkan alamat email yang valid.';
      notifyListeners();
      return false;
    }
    if (password.length < 6) {
      _error = 'Password minimal 6 karakter.';
      notifyListeners();
      return false;
    }

    final exists = _users.any((u) => u.email.toLowerCase() == normalizedEmail);
    if (exists) {
      _error = 'Email sudah terdaftar. Silakan masuk.';
      notifyListeners();
      return false;
    }

    final newUser = AppUser(
      name: name,
      email: normalizedEmail,
      password: password,
      favoriteArtists: [],
    );
    _users.add(newUser);
    _currentUser = newUser;
    _isGuest = false;
    _needsTasteSetup = true;
    _error = null;
    notifyListeners();
    return true;
  }

  void continueAsGuest() {
    _currentUser = null;
    _isGuest = true;
    _needsTasteSetup = false;
    _error = null;
    notifyListeners();
  }

  void setFavoriteArtists(List<String> artists) {
    final next =
        artists.isEmpty ? List.of(defaultArtists) : List.of(artists);
    if (_isGuest) {
      _guestArtists = next;
      notifyListeners();
      return;
    }
    final user = _currentUser;
    if (user == null) return;
    user.favoriteArtists = next;
    _needsTasteSetup = false;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  void signOut() {
    _currentUser = null;
    _isGuest = false;
    _needsTasteSetup = false;
    _error = null;
    notifyListeners();
  }
}
