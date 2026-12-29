import 'package:sqflite/sqflite.dart';

import '../models/app_user.dart';
import '../utils/password.dart';
import 'database_helper.dart';

/// Accounts of the app, saved in the users table.
class UserStore {
  AppUser? currentUser;

  // Emails are saved in lower case, so Maya@x.com and maya@x.com are the same.
  String _normalize(String email) => email.trim().toLowerCase();

  // Returns false if the email is already registered.
  Future<bool> register(AppUser user, String password) async {
    final db = await DatabaseHelper.instance.database;
    final salt = createSalt();
    try {
      await db.insert('users', {
        'name': user.name,
        'email': _normalize(user.email),
        'university': user.university,
        'password_hash': hashPassword(password, salt),
        'salt': salt,
      });
      return true;
    } on DatabaseException catch (e) {
      // The UNIQUE rule of the email column rejects repeated emails.
      if (e.isUniqueConstraintError()) return false;
      rethrow;
    }
  }

  // Returns false if the email or the password is wrong.
  Future<bool> login(String email, String password) async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [_normalize(email)],
    );
    if (rows.isEmpty) return false;

    // Same salt and same password give the same hash.
    final row = rows.first;
    final hash = hashPassword(password, row['salt'] as String);
    if (hash != row['password_hash']) return false;

    currentUser = AppUser.fromMap(row);
    return true;
  }

  Future<void> updateProfile({
    required String name,
    required String university,
  }) async {
    final user = currentUser;
    if (user == null) return;
    final db = await DatabaseHelper.instance.database;
    await db.update(
      'users',
      {'name': name, 'university': university},
      where: 'id = ?',
      whereArgs: [user.id],
    );
    currentUser = AppUser(
      id: user.id,
      name: name,
      email: user.email,
      university: university,
    );
  }

  void logout() => currentUser = null;
}

final userStore = UserStore();
