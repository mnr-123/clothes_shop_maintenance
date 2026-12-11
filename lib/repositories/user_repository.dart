import 'package:sqflite/sqflite.dart';

import '../core/utils/app_exception.dart';
import '../core/utils/password_hasher.dart';
import '../database/database_helper.dart';
import '../models/app_user.dart';

/// All database work for user accounts and the "stay signed in" setting.
class UserRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  static const String _sessionKey = 'session_user_id';

  /// Creates an account. The first account is the Shop Owner,
  /// every later account is Shop Staff.
  Future<AppUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final Database db = await _db;
    final String cleanEmail = email.trim().toLowerCase();

    final List<Map<String, Object?>> existing = await db.query(
      'users',
      columns: ['id'],
      where: 'email = ?',
      whereArgs: [cleanEmail],
    );
    if (existing.isNotEmpty) {
      throw const AppException('An account with this email already exists.');
    }

    final int count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM users'),
        ) ??
        0;
    final String role = count == 0 ? 'Shop Owner' : 'Shop Staff';
    final String salt = PasswordHasher.generateSalt();

    final int id = await db.insert('users', {
      'full_name': fullName.trim(),
      'email': cleanEmail,
      'password_hash': PasswordHasher.hash(password, salt),
      'salt': salt,
      'role': role,
      'created_at': DateTime.now().toIso8601String(),
    });

    return AppUser(id: id, fullName: fullName.trim(), email: cleanEmail, role: role);
  }

  /// Returns the user if the email and password are correct, otherwise null.
  Future<AppUser?> login(String email, String password) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
    if (rows.isEmpty) return null;

    final Map<String, Object?> row = rows.first;
    final bool ok = PasswordHasher.verify(
      password,
      row['salt'] as String,
      row['password_hash'] as String,
    );
    return ok ? AppUser.fromMap(row) : null;
  }

  /// Changes the password after checking the current one.
  Future<void> changePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    final Database db = await _db;
    final rows = await db.query('users', where: 'id = ?', whereArgs: [userId]);
    if (rows.isEmpty) {
      throw const AppException('This account no longer exists.');
    }
    final bool ok = PasswordHasher.verify(
      currentPassword,
      rows.first['salt'] as String,
      rows.first['password_hash'] as String,
    );
    if (!ok) {
      throw const AppException('The current password is incorrect.');
    }
    final String salt = PasswordHasher.generateSalt();
    await db.update(
      'users',
      {
        'salt': salt,
        'password_hash': PasswordHasher.hash(newPassword, salt),
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<AppUser?> getById(int id) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  Future<int?> getSessionUserId() async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [_sessionKey],
    );
    if (rows.isEmpty) return null;
    return int.tryParse(rows.first['value'] as String);
  }

  /// Saves who is signed in. Pass null to sign out.
  Future<void> setSessionUserId(int? id) async {
    final Database db = await _db;
    if (id == null) {
      await db.delete('app_settings', where: 'key = ?', whereArgs: [_sessionKey]);
    } else {
      await db.insert(
        'app_settings',
        {'key': _sessionKey, 'value': '$id'},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }
}
