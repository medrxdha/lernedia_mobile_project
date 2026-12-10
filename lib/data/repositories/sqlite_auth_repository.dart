import 'package:sqflite/sqflite.dart';
import '../databases/app_database.dart';
import 'auth_repository.dart';

class SqliteAuthRepository implements AuthRepository {
  Future<Database> get _db => AppDatabase.instance.db;

  @override
  Future<Map<String, dynamic>> getAllUsers() async {
    final db = await _db;
    final rows = await db.query('users');
    return {for (final r in rows) r['email'] as String: _toMap(r)};
  }

  @override
  Future<Map<String, dynamic>?> findUser(String email) async {
    final db = await _db;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return rows.isEmpty ? null : _toMap(rows.first);
  }

  @override
  Future<void> saveUser(String email, Map<String, dynamic> data) async {
    final db = await _db;
    // Use ON CONFLICT instead of REPLACE to keep the same user ID
    await db.rawInsert('''
      INSERT INTO users
        (email, full_name, phone_number, password_salt, password_hash, created_at)
      VALUES (?, ?, ?, ?, ?, ?)
      ON CONFLICT(email) DO UPDATE SET
        full_name      = excluded.full_name,
        phone_number   = excluded.phone_number,
        password_salt  = excluded.password_salt,
        password_hash  = excluded.password_hash
    ''', [
      email,
      data['fullName'] ?? '',
      data['phoneNumber'] ?? '',
      data['salt'] ?? '',
      data['hash'] ?? '',
      data['createdAt'] ?? DateTime.now().toIso8601String(),
    ]);
  }

  @override
  Future<SessionData?> getSession() async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT u.email AS email, s.login_at AS login_at
      FROM session s
      JOIN users u ON u.id = s.user_id
      WHERE s.id = 1
    ''');
    
    if (rows.isEmpty) return null;
    
    return SessionData(
      email: rows.first['email'] as String,
      loginAt: DateTime.tryParse(rows.first['login_at'] as String) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  @override
  Future<void> saveSession(SessionData session) async {
    final db = await _db;
    final rows = await db.query(
      'users',
      columns: ['id'],
      where: 'email = ?',
      whereArgs: [session.email],
      limit: 1,
    );
    if (rows.isEmpty) throw StateError('No user row for ${session.email}');
    
    await db.insert(
      'session',
      {
        'id': 1,
        'user_id': rows.first['id'],
        'login_at': session.loginAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> clearSession() async {
    final db = await _db;
    await db.delete('session', where: 'id = 1');
  }

  Map<String, dynamic> _toMap(Map<String, Object?> r) => {
        'id': r['id'],
        'fullName': r['full_name'],
        'phoneNumber': r['phone_number'],
        'salt': r['password_salt'],
        'hash': r['password_hash'],
        'createdAt': r['created_at'],
      };
}