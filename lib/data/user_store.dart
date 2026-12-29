import '../models/app_user.dart';

/// Accounts of the app. For now they live in memory, so they are lost when
/// the app closes. The methods are async so a database can replace this later.
class UserStore {
  final Map<String, AppUser> _users = {};
  final Map<String, String> _passwords = {};

  AppUser? currentUser;

  // Emails are compared in lower case.
  String _key(String email) => email.trim().toLowerCase();

  // Returns false if the email is already registered.
  Future<bool> register(AppUser user, String password) async {
    final key = _key(user.email);
    if (_users.containsKey(key)) return false;
    _users[key] = user;
    _passwords[key] = password;
    return true;
  }

  // Returns false if the email or the password is wrong.
  Future<bool> login(String email, String password) async {
    final key = _key(email);
    if (!_users.containsKey(key) || _passwords[key] != password) return false;
    currentUser = _users[key];
    return true;
  }

  Future<void> updateProfile({
    required String name,
    required String university,
  }) async {
    final user = currentUser;
    if (user == null) return;
    final updated = AppUser(
      name: name,
      email: user.email,
      university: university,
    );
    _users[_key(user.email)] = updated;
    currentUser = updated;
  }

  void logout() => currentUser = null;
}

final userStore = UserStore();
