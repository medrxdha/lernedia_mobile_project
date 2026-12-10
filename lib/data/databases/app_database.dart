import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'lernedia.db');
    
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, _) async {
        // ── F1. AUTHENTICATION & USER PROFILE ───────────────────────
        // Includes onboarding data (occupation, age, goal)
        await db.execute('''
          CREATE TABLE users (
            id             INTEGER PRIMARY KEY AUTOINCREMENT,
            email          TEXT NOT NULL UNIQUE,
            full_name      TEXT NOT NULL,
            phone_number   TEXT NOT NULL,
            password_salt  TEXT NOT NULL,
            password_hash  TEXT NOT NULL,
            occupation     TEXT,
            age            TEXT,
            learning_goal  TEXT,
            created_at     TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE session (
            id       INTEGER PRIMARY KEY CHECK (id = 1),
            user_id  INTEGER NOT NULL,
            login_at TEXT NOT NULL,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
          )
        ''');

        // ── F2. TOPIC SELECTION ─────────────────────────────────────
        await db.execute('''
          CREATE TABLE topics (
            id    INTEGER PRIMARY KEY AUTOINCREMENT,
            name  TEXT NOT NULL UNIQUE
          )
        ''');

        await db.execute('''
          CREATE TABLE user_topics (
            user_id  INTEGER NOT NULL,
            topic_id INTEGER NOT NULL,
            PRIMARY KEY (user_id, topic_id),
            FOREIGN KEY (user_id)  REFERENCES users(id)  ON DELETE CASCADE,
            FOREIGN KEY (topic_id) REFERENCES topics(id) ON DELETE CASCADE
          )
        ''');

        // Seed the default topics from your onboarding screen
        final defaultTopics = [
          'AI', 'Science', 'Psychology', 'Health', 
          'History', 'Business', 'Philosophy'
        ];
        for (final topic in defaultTopics) {
          await db.insert('topics', {'name': topic});
        }

        // ── F3 & F5. DAILY ARTICLE & PROGRESS/STREAKS ───────────────
        // Tracks every article the user opens. Used to enforce the 
        // 2-articles-per-day limit and calculate streaks.
        await db.execute('''
          CREATE TABLE read_history (
            id            INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id       INTEGER NOT NULL,
            article_url   TEXT NOT NULL,
            article_title TEXT NOT NULL,
            category      TEXT NOT NULL,
            read_at       TEXT NOT NULL, 
            UNIQUE(user_id, article_url), 
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
          )
        ''');

        // ── F4. QUIZ ON THE ARTICLE ─────────────────────────────────
        // Tracks quiz scores to power the "Quizzes taken" stat in Profile
        await db.execute('''
          CREATE TABLE quiz_attempts (
            id              INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id         INTEGER NOT NULL,
            article_url     TEXT NOT NULL, 
            score           INTEGER NOT NULL,
            total_questions INTEGER NOT NULL DEFAULT 4,
            attempted_at    TEXT NOT NULL,
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
          )
        ''');

        // ── F6. PERSONAL LIBRARY ────────────────────────────────────
        // Only stores full article data when the user explicitly taps "Save"
        await db.execute('''
          CREATE TABLE saved_articles (
            user_id       INTEGER NOT NULL,
            article_url   TEXT NOT NULL,
            article_title TEXT NOT NULL,
            summary       TEXT,
            image_url     TEXT,
            category      TEXT NOT NULL,
            saved_at      TEXT NOT NULL,
            PRIMARY KEY (user_id, article_url),
            FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }
}