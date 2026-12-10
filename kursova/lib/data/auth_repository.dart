import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import 'database.dart';
import 'models.dart';

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
  @override
  String toString() => message;
}

class AuthRepository {
  AuthRepository._();
  static final instance = AuthRepository._();

  final current = ValueNotifier<AppUser?>(null);

  Database get _db => AppDatabase.instance.db;

  static const _iterations = 10000;

  Future<void> restoreSession() async {
    final rows = await _db.rawQuery('''
      SELECT u.* FROM session s JOIN users u ON u.id = s.user_id
      WHERE s.id = 1''');
    current.value = rows.isEmpty ? null : AppUser.fromRow(rows.first);
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final salt = _randomSalt();
    final now = DateTime.now().toIso8601String();
    final int id;
    try {
      id = await _db.insert('users', {
        'name': name.trim(),
        'email': normalizeEmail(email),
        'password_hash': hashPassword(password, salt),
        'salt': salt,
        'created_at': now,
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AuthException('Користувач з такою поштою вже існує');
      }
      rethrow;
    }
    final user = AppUser(
      id: id,
      name: name.trim(),
      email: normalizeEmail(email),
      createdAt: DateTime.parse(now),
    );
    await _startSession(user);
    return user;
  }

  Future<AppUser> login(String email, String password) async {
    final row = await _findByEmail(email);
    if (row == null || !_checkPassword(row, password)) {
      throw const AuthException('Невірна пошта або пароль');
    }
    final user = AppUser.fromRow(row);
    await _startSession(user);
    return user;
  }

  Future<void> logout() async {
    await _db.delete('session');
    current.value = null;
  }

  Future<void> deleteAccount(String password) async {
    final user = current.value;
    if (user == null) throw const AuthException('Ви не увійшли');
    final row = await _findByEmail(user.email);
    if (row == null || !_checkPassword(row, password)) {
      throw const AuthException('Невірний пароль');
    }
    await _db.delete('users', where: 'id = ?', whereArgs: [user.id]);
    current.value = null;
  }

  Future<Map<String, Object?>?> _findByEmail(String email) async {
    final rows = await _db.query(
      'users',
      where: 'email = ?',
      whereArgs: [normalizeEmail(email)],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  bool _checkPassword(Map<String, Object?> row, String password) =>
      hashPassword(password, row['salt'] as String) == row['password_hash'];

  Future<void> _startSession(AppUser user) async {
    await _db.insert('session', {
      'id': 1,
      'user_id': user.id,
      'started_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    current.value = user;
  }

  static String normalizeEmail(String email) => email.trim().toLowerCase();

  static String _randomSalt() {
    final r = Random.secure();
    return base64Encode(List<int>.generate(16, (_) => r.nextInt(256)));
  }

  static String hashPassword(String password, String salt) {
    final hmac = Hmac(sha256, utf8.encode(password));
    final block = Uint8List.fromList([...base64Decode(salt), 0, 0, 0, 1]);
    var u = hmac.convert(block).bytes;
    final out = List<int>.from(u);
    for (var i = 1; i < _iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < out.length; j++) {
        out[j] ^= u[j];
      }
    }
    return base64Encode(out);
  }
}

class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

  static String? name(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Вкажіть імʼя';
    if (t.length > 40) return 'Не довше 40 символів';
    return null;
  }

  static String? email(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return 'Вкажіть пошту';
    if (!_email.hasMatch(t)) return 'Схоже, в адресі помилка';
    return null;
  }

  static String? password(String? v) {
    final t = v ?? '';
    if (t.length < 8) return 'Щонайменше 8 символів';
    if (t.trim().isEmpty) return 'Пароль не може складатися з пробілів';
    return null;
  }
}
