import 'package:flutter/foundation.dart';
import 'package:myapp/core/sqflite_init_io.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:myapp/core/db_service.dart';
import 'package:myapp/services/mock_data.dart';
import 'package:myapp/services/seed_service.dart';
import 'package:myapp/services/database_service.dart';
// ignore: unused_import
import 'package:myapp/core/sqflite_init.dart';

class AppConfig {
  static Future<bool> initializeApp() async {
    try {
      // Initialize sqflite for all platforms
      initializeSqflite();
      // On web we skip native SQLite initialization (sqflite_common_ffi unsupported)
      if (!kIsWeb) {
        // Initialize database
        await DatabaseService.getDatabase();
      } else {
        // Ensure a demo user exists in storage for web fallback flows
        final existingId = await AuthService.getCurrentUserId();
        if (existingId == null) {
          await AuthService.saveDefaultUser('web_demo_user');
        }
      }

      // Create or ensure default user exists
      await _ensureDefaultUser();

      // On web load persisted mock workouts and seed defaults if needed
      if (kIsWeb) {
        await MockData.loadMockWorkouts();
        final userId = await AuthService.getCurrentUserId() ?? 'web_demo_user';
        await MockData.populateDefaultWorkoutsIfNeeded(userId);
      } else {
        // Non-web: Always try to load workouts for current user and seed DB if needed
        final userId = await AuthService.getCurrentUserId();
        if (userId != null) {
          await SeedService.populateDefaultWorkoutsIfNeeded(userId);
        }
      }

      return true;
    } catch (e) {
      print('Error initializing app: $e');
      return false;
    }
  }

  static Future<void> _ensureDefaultUser() async {
    try {
      if (kIsWeb) return;
      final db = DatabaseServiceImpl();

      // Check if any user exists
      final existingUsers = await db.getAllUsers();

      // If no users exist, create a default user
      if (existingUsers.isEmpty) {
        final defaultUser = await db.createUser(
          'demo_user',
          'demo@example.com',
          'demo123',
        );

        if (defaultUser != null) {
          // Save default user to secure storage
          await AuthService.saveDefaultUser(defaultUser.id);
        }
      } else if (existingUsers.isNotEmpty) {
        // If user exists but not logged in, ensure we're logged in with first user
        final loggedInUserId = await AuthService.getCurrentUserId();
        if (loggedInUserId == null) {
          // Not logged in, log in with first user
          await AuthService.saveDefaultUser(existingUsers.first.id);
        }
      }
    } catch (e) {
      print('Error ensuring default user: $e');
    }
  }

  static Future<bool> isUserLoggedIn() async {
    return AuthService.isLoggedIn();
  }
}
