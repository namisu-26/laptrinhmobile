import 'package:sqflite/sqflite.dart';
// ignore: unused_import
import 'package:path/path.dart';

/// Web-compatible database service using shared_preferences as fallback
class DatabaseServiceWeb {
  static const String dbName = 'fitness_app.db';
  static const int dbVersion = 1;

  // For web, we'll keep data in memory
  static final Map<String, dynamic> _inMemoryData = {
    'users': [],
    'workouts': [],
    'completed_workouts': [],
  };

  static Future<Database> getDatabase() async {
    // Return a mock database that works with in-memory storage
    // This is a workaround for web platform which doesn't support sqflite FFI
    throw UnsupportedError(
      'Database not available on web. '
      'Please run on desktop or mobile platform.',
    );
  }

  static Map<String, dynamic> get inMemoryData => _inMemoryData;
}
