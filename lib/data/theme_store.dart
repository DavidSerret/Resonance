import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import 'database_helper.dart';

/// Theme chosen in Profile. It belongs to the phone and not to the account,
/// so Login and Register use it too.
class ThemeStore extends ChangeNotifier {
  static const _key = 'theme_mode';

  ThemeMode _mode = ThemeMode.system;
  ThemeMode get mode => _mode;

  // Reads the saved choice when the app starts.
  Future<void> load() async {
    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: [_key],
    );
    // System is used until the user chooses something.
    _mode = rows.isEmpty
        ? ThemeMode.system
        : ThemeMode.values.byName(rows.first['value'] as String);
    notifyListeners();
  }

  // Changes the screen first and then saves, so there is no delay.
  Future<void> setMode(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    final db = await DatabaseHelper.instance.database;
    await db.insert('settings', {
      'key': _key,
      'value': mode.name,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

final themeStore = ThemeStore();
