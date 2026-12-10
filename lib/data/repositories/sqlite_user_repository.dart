import 'package:sqflite/sqflite.dart';
import '../databases/app_database.dart';
import 'user_repository.dart';

class SqliteUserRepository implements UserRepository {
  Future<Database> get _db => AppDatabase.instance.db;

  @override
  Future<void> saveOnboardingProfile({
    required int userId,
    required String occupation,
    required String age,
    required String learningGoal,
  }) async {
    final db = await _db;
    await db.update(
      'users',
      {
        'occupation': occupation,
        'age': age,
        'learning_goal': learningGoal,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  @override
  Future<void> saveUserTopics({
    required int userId,
    required List<String> topicNames,
  }) async {
    final db = await _db;
    
    // Clear old topics
    await db.delete('user_topics', where: 'user_id = ?', whereArgs: [userId]);

    // Insert new ones
    for (final name in topicNames) {
      final rows = await db.query('topics', columns: ['id'], where: 'name = ?', whereArgs: [name], limit: 1);
      if (rows.isNotEmpty) {
        final topicId = rows.first['id'];
        await db.insert('user_topics', {
          'user_id': userId,
          'topic_id': topicId,
        });
      }
    }
  }

  @override
  Future<List<String>> getUserTopics(int userId) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT t.name 
      FROM user_topics ut
      JOIN topics t ON t.id = ut.topic_id
      WHERE ut.user_id = ?
    ''', [userId]);
    
    return rows.map((r) => r['name'] as String).toList();
  }
}