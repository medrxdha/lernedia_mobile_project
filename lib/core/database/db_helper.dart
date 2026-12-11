import 'dart:io' show Platform;
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DBHelper {
  DBHelper._internal();
  static final DBHelper instance = DBHelper._internal();

  static const String _databaseName = 'lernedia.db';
  static const int _databaseVersion = 1;

  Database? _database;

  Future<Database> getDatabase() async {
    if (_database != null) return _database!;

    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
    return _database!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        occupation TEXT NOT NULL,
        age TEXT NOT NULL,
        learning_goal TEXT NOT NULL,
        quizzes_taken INTEGER NOT NULL DEFAULT 10,
        day_streak INTEGER NOT NULL DEFAULT 5
      )
    ''');

    await db.execute('''
      CREATE TABLE topic_progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        completed INTEGER NOT NULL,
        total INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE quiz_questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        topic TEXT NOT NULL,
        question TEXT NOT NULL,
        option_a TEXT NOT NULL,
        option_b TEXT NOT NULL,
        option_c TEXT NOT NULL,
        option_d TEXT NOT NULL,
        correct_index INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE quiz_attempts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        topic TEXT NOT NULL,
        score INTEGER NOT NULL,
        total_questions INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Seed initial profile
    await db.insert('user_profile', {
      'full_name': 'Username',
      'email': 'username@email.com',
      'phone': '+00 123 456 789',
      'occupation': 'Student',
      'age': '20',
      'learning_goal': 'Build a daily learning habit',
      'quizzes_taken': 10,
      'day_streak': 5,
    });

    // Seed initial topic progress
    await db.insert('topic_progress', {
      'title': 'Topic 1',
      'completed': 8,
      'total': 10,
    });
    await db.insert('topic_progress', {
      'title': 'Topic 2',
      'completed': 6,
      'total': 8,
    });
    await db.insert('topic_progress', {
      'title': 'Topic 3',
      'completed': 5,
      'total': 8,
    });
    await db.insert('topic_progress', {
      'title': 'Topic 4',
      'completed': 3,
      'total': 10,
    });

    // Seed sample quiz questions
    await db.insert('quiz_questions', {
      'topic': 'Science',
      'question': 'Which technique improves long-term memory most effectively?',
      'option_a': 'Re-reading notes once',
      'option_b': 'Active recall with spaced repetition',
      'option_c': 'Highlighting every sentence',
      'option_d': 'Cramming before a test',
      'correct_index': 1,
    });
    await db.insert('quiz_questions', {
      'topic': 'Science',
      'question': 'What is the primary goal of spaced repetition?',
      'option_a': 'Reviewing right before forgetting',
      'option_b': 'Reading faster without breaks',
      'option_c': 'Memorizing only definitions',
      'option_d': 'Skipping difficult topics',
      'correct_index': 0,
    });
    await db.insert('quiz_questions', {
      'topic': 'Technology',
      'question': 'In Flutter, what does a Cubit emit to update the UI?',
      'option_a': 'Routes',
      'option_b': 'States',
      'option_c': 'Widgets',
      'option_d': 'Schemas',
      'correct_index': 1,
    });
  }
}