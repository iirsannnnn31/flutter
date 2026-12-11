import 'package:flutter/foundation.dart';
import '../data/app_data.dart';
import '../models/models.dart';

class AuthService extends ChangeNotifier {
  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == 'admin';
  bool get isOwner => _currentUser?.role == 'owner';

  String? login(String username, String password, String role) {
    final u = username.trim();
    final p = password.trim();
    try {
      final user = AppData.instance.users.firstWhere(
        (x) => x.username == u && x.password == p && x.role == role,
      );
      _currentUser = user;
      notifyListeners();
      return null;
    } catch (_) {
      return 'Username, password, atau role salah.';
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}
