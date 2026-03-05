// ignore: unused_import
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../core/db_service.dart';
import '../models/user.dart';
import '../models/workout.dart';
import '../models/completed_workout.dart';

const uuid = Uuid();

class DatabaseServiceImpl {
  // User CRUD Operations
  Future<User?> createUser(
    String username,
    String email,
    String passwordHash,
  ) async {
    final db = await DatabaseService.getDatabase();
    final userId = uuid.v4();
    final now = DateTime.now();

    try {
      await db.insert('users', {
        'id': userId,
        'username': username,
        'email': email,
        'passwordHash': passwordHash,
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
      });

      return User(
        id: userId,
        username: username,
        email: email,
        passwordHash: passwordHash,
        createdAt: now,
        updatedAt: now,
      );
    } catch (e) {
      return null;
    }
  }

  Future<User?> getUserByUsername(String username) async {
    final db = await DatabaseService.getDatabase();
    final result = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );

    if (result.isEmpty) return null;
    return User.fromJson(result.first);
  }

  Future<User?> getUserById(String userId) async {
    final db = await DatabaseService.getDatabase();
    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );

    if (result.isEmpty) return null;
    return User.fromJson(result.first);
  }

  Future<List<User>> getAllUsers() async {
    final db = await DatabaseService.getDatabase();
    final result = await db.query('users');
    return result.map((json) => User.fromJson(json)).toList();
  }

  Future<bool> updateUser(User user) async {
    final db = await DatabaseService.getDatabase();
    final count = await db.update(
      'users',
      user.copyWith(updatedAt: DateTime.now()).toJson(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
    return count > 0;
  }

  Future<bool> deleteUser(String userId) async {
    final db = await DatabaseService.getDatabase();
    final count = await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
    );
    return count > 0;
  }

  // Workout CRUD Operations
  Future<Workout?> createWorkout(
    String userId,
    String name,
    String description,
    List<String> exerciseIds,
    List<String> scheduledDays,
  ) async {
    final db = await DatabaseService.getDatabase();
    final workoutId = uuid.v4();
    final now = DateTime.now();

    try {
      await db.insert('workouts', {
        'id': workoutId,
        'userId': userId,
        'name': name,
        'description': description,
        'exerciseIds': exerciseIds.join(','),
        'scheduledDays': scheduledDays.join(','),
        'createdAt': now.toIso8601String(),
        'updatedAt': now.toIso8601String(),
      });

      return Workout(
        id: workoutId,
        userId: userId,
        name: name,
        description: description,
        exerciseIds: exerciseIds,
        scheduledDays: scheduledDays,
        createdAt: now,
        updatedAt: now,
      );
    } catch (e) {
      return null;
    }
  }

  Future<Workout?> getWorkoutById(String workoutId) async {
    final db = await DatabaseService.getDatabase();
    final result = await db.query(
      'workouts',
      where: 'id = ?',
      whereArgs: [workoutId],
    );

    if (result.isEmpty) return null;
    return Workout.fromJson(result.first);
  }

  Future<List<Workout>> getAllUserWorkouts(String userId) async {
    final db = await DatabaseService.getDatabase();
    final result = await db.query(
      'workouts',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );

    return result.map((json) => Workout.fromJson(json)).toList();
  }

  Future<List<Workout>> getWorkoutsForDay(String userId, String dayName) async {
    final workouts = await getAllUserWorkouts(userId);
    return workouts.where((w) => w.scheduledDays.contains(dayName)).toList();
  }

  Future<bool> updateWorkout(Workout workout) async {
    final db = await DatabaseService.getDatabase();
    final count = await db.update(
      'workouts',
      workout.copyWith(updatedAt: DateTime.now()).toJson(),
      where: 'id = ?',
      whereArgs: [workout.id],
    );
    return count > 0;
  }

  Future<bool> deleteWorkout(String workoutId) async {
    final db = await DatabaseService.getDatabase();
    final count = await db.delete(
      'workouts',
      where: 'id = ?',
      whereArgs: [workoutId],
    );
    return count > 0;
  }

  // Completed Workout Operations
  Future<CompletedWorkout?> logCompletedWorkout(
    String userId,
    String workoutId,
    int totalCalories,
    int totalTime,
    int exercisesCompleted,
    int totalExercises,
  ) async {
    final db = await DatabaseService.getDatabase();
    final completedWorkoutId = uuid.v4();
    final now = DateTime.now();
    final streak = await getStreakCount(userId);

    try {
      await db.insert('completed_workouts', {
        'id': completedWorkoutId,
        'userId': userId,
        'workoutId': workoutId,
        'completedAt': now.toIso8601String(),
        'totalCalories': totalCalories,
        'totalTime': totalTime,
        'exercisesCompleted': exercisesCompleted,
        'totalExercises': totalExercises,
        'streak': streak + 1,
      });

      return CompletedWorkout(
        id: completedWorkoutId,
        userId: userId,
        workoutId: workoutId,
        completedAt: now,
        totalCalories: totalCalories,
        totalTime: totalTime,
        exercisesCompleted: exercisesCompleted,
        totalExercises: totalExercises,
        streak: streak + 1,
      );
    } catch (e) {
      return null;
    }
  }

  Future<CompletedWorkout?> getTodayCompletedWorkout(String userId) async {
    final db = await DatabaseService.getDatabase();
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final result = await db.query(
      'completed_workouts',
      where: 'userId = ? AND completedAt >= ? AND completedAt < ?',
      whereArgs: [
        userId,
        startOfDay.toIso8601String(),
        endOfDay.toIso8601String(),
      ],
      orderBy: 'completedAt DESC',
      limit: 1,
    );

    if (result.isEmpty) return null;
    return CompletedWorkout.fromJson(result.first);
  }

  Future<List<CompletedWorkout>> getCompletedWorkoutHistory(
    String userId, {
    int limit = 30,
  }) async {
    final db = await DatabaseService.getDatabase();
    final result = await db.query(
      'completed_workouts',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'completedAt DESC',
      limit: limit,
    );

    return result.map((json) => CompletedWorkout.fromJson(json)).toList();
  }

  Future<int> getStreakCount(String userId) async {
    final db = await DatabaseService.getDatabase();
    final result = await db.query(
      'completed_workouts',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'completedAt DESC',
      limit: 1,
    );

    if (result.isEmpty) return 0;
    return (result.first['streak'] as int?) ?? 0;
  }

  Future<int> getTotalCaloriesToday(String userId) async {
    final db = await DatabaseService.getDatabase();
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final result = await db.rawQuery(
      'SELECT SUM(totalCalories) as total FROM completed_workouts WHERE userId = ? AND completedAt >= ? AND completedAt < ?',
      [userId, startOfDay.toIso8601String(), endOfDay.toIso8601String()],
    );

    if (result.isEmpty || result.first['total'] == null) return 0;
    return (result.first['total'] as num?)?.toInt() ?? 0;
  }

  Future<int> getWorkoutsCompletedToday(String userId) async {
    final db = await DatabaseService.getDatabase();
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final result = await db.query(
      'completed_workouts',
      where: 'userId = ? AND completedAt >= ? AND completedAt < ?',
      whereArgs: [
        userId,
        startOfDay.toIso8601String(),
        endOfDay.toIso8601String(),
      ],
    );

    return result.length;
  }
}
