import 'package:flutter/foundation.dart';
import 'package:wisata_candi/data/candi_data.dart';
import 'package:wisata_candi/models/candi.dart';

class UserAccount {
  String fullName;
  final String username;
  final String password;

  UserAccount({
    required this.fullName,
    required this.username,
    required this.password,
  });
}

class UserSession extends ChangeNotifier {
  UserSession._internal();
  static final UserSession instance = UserSession._internal();

  bool _isSignedIn = false;
  UserAccount? _currentUser;

  final List<UserAccount> _registeredUsers = [
    UserAccount(
      fullName: 'Pengunjung Wisata Candi',
      username: 'user',
      password: 'password123',
    ),
  ];

  bool get isSignedIn => _isSignedIn;
  String get fullName => _currentUser?.fullName ?? 'Pengguna Tamu';
  String get username => _currentUser?.username ?? '-';
  int get favoriteCount => candiList.where((candi) => candi.isFavorite).length;

  String? signIn(String username, String password) {
    final trimmedUsername = username.trim();
    for (final user in _registeredUsers) {
      if (user.username == trimmedUsername && user.password == password) {
        _currentUser = user;
        _isSignedIn = true;
        notifyListeners();
        return null;
      }
    }
    return 'Username atau password salah';
  }

  String? signUp({
    required String fullName,
    required String username,
    required String password,
  }) {
    final trimmedUsername = username.trim();
    final trimmedFullName = fullName.trim();
    final exists = _registeredUsers.any(
      (user) => user.username.toLowerCase() == trimmedUsername.toLowerCase(),
    );
    if (exists) {
      return 'Username sudah terdaftar';
    }
    _registeredUsers.add(
      UserAccount(
        fullName: trimmedFullName,
        username: trimmedUsername,
        password: password,
      ),
    );
    return null;
  }

  void updateFullName(String newFullName) {
    if (_currentUser != null && newFullName.trim().isNotEmpty) {
      _currentUser!.fullName = newFullName.trim();
      notifyListeners();
    }
  }

  void toggleFavorite(Candi candi) {
    candi.isFavorite = !candi.isFavorite;
    notifyListeners();
  }

  void signOut() {
    _isSignedIn = false;
    _currentUser = null;
    notifyListeners();
  }
}
