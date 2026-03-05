// ignore: unused_import
import 'package:myapp/services/mock_data.dart';
import 'database_service.dart';

class SeedService {
  static final DatabaseServiceImpl _db = DatabaseServiceImpl();

  static Future<void> populateDefaultWorkoutsIfNeeded(String userId) async {
    final existingWorkouts = await _db.getAllUserWorkouts(userId);
    if (existingWorkouts.isNotEmpty) {
      return; // Already seeded
    }

    // Create default workout plans
    await _db.createWorkout(
      userId,
      'Upper Body Day',
      'Focus on chest, shoulders, and back exercises',
      ['1', '6', '9'], // Push-ups, Bench Press, Pull-ups
      ['Monday', 'Thursday'],
    );

    await _db.createWorkout(
      userId,
      'Lower Body Day',
      'Focus on legs and glutes',
      ['2', '8', '11'], // Squats, Cycling, Lunges
      ['Tuesday', 'Friday'],
    );

    await _db.createWorkout(
      userId,
      'Cardio & Core',
      'Full body cardio with core strengthening',
      ['3', '4', '13', '7'], // Running, Plank Hold, Mountain Climbers, Burpees
      ['Wednesday', 'Saturday'],
    );

    await _db.createWorkout(
      userId,
      'Flexibility & Recovery',
      'Yoga and stretching for recovery',
      ['10', '14'], // Stretching, Yoga
      ['Sunday'],
    );
  }
}