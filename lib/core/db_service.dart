import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseService {
  static const String dbName = 'fitness_app.db';
  static const int dbVersion = 1;

  static Database? _database;

  static Future<Database> getDatabase() async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initializeDatabase();
    return _database!;
  }

  static Future<Database> _initializeDatabase() async {
    try {
      // Set databaseFactory for sqflite_common_ffi support
      databaseFactory = databaseFactoryFfi;

      final databasePath = await getDatabasesPath();
      final path = join(databasePath, dbName);

      return openDatabase(
        path,
        version: dbVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      print('Database initialization error: $e');
      // If databaseFactory is not initialized, try explicit initialization
      if (e.toString().contains('databaseFactory') ||
          e.toString().contains('factory') ||
          e.toString().contains('initialization')) {
        // For web platform, we need to properly set up the database factory
        // Try using a simple in-memory approach or localStorage fallback
        throw Exception(
          'Database initialization failed. '
          'Please ensure sqflite_common_ffi is properly imported and initialized.',
        );
      }
      rethrow;
    }
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        username TEXT UNIQUE NOT NULL,
        email TEXT UNIQUE NOT NULL,
        passwordHash TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE workouts (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        exerciseIds TEXT NOT NULL,
        scheduledDays TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (userId) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE completed_workouts (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        workoutId TEXT NOT NULL,
        completedAt TEXT NOT NULL,
        totalCalories INTEGER NOT NULL,
        totalTime INTEGER NOT NULL,
        exercisesCompleted INTEGER NOT NULL,
        totalExercises INTEGER NOT NULL,
        streak INTEGER NOT NULL,
        FOREIGN KEY (userId) REFERENCES users (id),
        FOREIGN KEY (workoutId) REFERENCES workouts (id)
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_completed_workouts_userId_date ON completed_workouts(userId, completedAt)
    ''');
  }

  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Handle future migrations here
  }

  static Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
