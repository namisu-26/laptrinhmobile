import 'dart:convert';

import 'package:myapp/models/exercise.dart';
import 'package:myapp/models/workout.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _uuid = Uuid();

class MockData {
  static final List<Exercise> exercises = [
    const Exercise(
      id: '1',
      name: 'Push-ups',
      description:
          'Classic upper body exercise. Start in plank position and lower your body until chest nearly touches the ground.',
      muscleGroup: 'Chest',
      difficulty: 'Beginner',
      caloriesBurned: 8,
      icon: '💪',
    ),
    const Exercise(
      id: '2',
      name: 'Squats',
      description:
          'Lower body compound movement. Stand with feet shoulder-width apart and lower hips back and down.',
      muscleGroup: 'Legs',
      difficulty: 'Beginner',
      caloriesBurned: 12,
      icon: '🦵',
    ),
    const Exercise(
      id: '3',
      name: 'Running',
      description:
          'Cardiovascular exercise to improve endurance and burn calories. Start with moderate pace.',
      muscleGroup: 'Full Body',
      difficulty: 'Intermediate',
      caloriesBurned: 15,
      icon: '🏃',
    ),
    const Exercise(
      id: '4',
      name: 'Plank Hold',
      description:
          'Core strengthening exercise. Maintain a straight line from head to heels for time.',
      muscleGroup: 'Core',
      difficulty: 'Beginner',
      caloriesBurned: 6,
      icon: '📍',
    ),
    const Exercise(
      id: '5',
      name: 'Deadlifts',
      description:
          'Full body compound lift. Lift a barbell from ground to hip level with proper form.',
      muscleGroup: 'Back',
      difficulty: 'Advanced',
      caloriesBurned: 18,
      icon: '🏋️',
    ),
    const Exercise(
      id: '6',
      name: 'Bench Press',
      description:
          'Upper body pressing movement. Lie on bench and press weight up from chest.',
      muscleGroup: 'Chest',
      difficulty: 'Intermediate',
      caloriesBurned: 14,
      icon: '💪',
    ),
    const Exercise(
      id: '7',
      name: 'Burpees',
      description:
          'Full body explosive exercise. Squat, jump back to plank, do push-up, jump forward.',
      muscleGroup: 'Full Body',
      difficulty: 'Advanced',
      caloriesBurned: 20,
      icon: '⚡',
    ),
    const Exercise(
      id: '8',
      name: 'Cycling',
      description:
          'Low-impact cardio exercise. Ride a bike at steady pace for endurance training.',
      muscleGroup: 'Legs',
      difficulty: 'Intermediate',
      caloriesBurned: 16,
      icon: '🚴',
    ),
    const Exercise(
      id: '9',
      name: 'Pull-ups',
      description:
          'Upper body pulling exercise. Hang from bar and pull body up until chin over bar.',
      muscleGroup: 'Back',
      difficulty: 'Intermediate',
      caloriesBurned: 10,
      icon: '⬆️',
    ),
    const Exercise(
      id: '10',
      name: 'Stretching',
      description:
          'Flexibility and mobility work. Hold stretches for 20-30 seconds per muscle group.',
      muscleGroup: 'Full Body',
      difficulty: 'Beginner',
      caloriesBurned: 3,
      icon: '🧘',
    ),
    const Exercise(
      id: '11',
      name: 'Lunges',
      description:
          'Single leg exercise. Step forward and lower hips until both knees bent at 90 degrees.',
      muscleGroup: 'Legs',
      difficulty: 'Beginner',
      caloriesBurned: 9,
      icon: '🦵',
    ),
    const Exercise(
      id: '12',
      name: 'Swimming',
      description:
          'Full body low-impact cardio. Swim multiple laps using various strokes.',
      muscleGroup: 'Full Body',
      difficulty: 'Intermediate',
      caloriesBurned: 17,
      icon: '🏊',
    ),
    const Exercise(
      id: '13',
      name: 'Mountain Climbers',
      description:
          'High-intensity cardio. In plank position, alternately drive knees to chest rapidly.',
      muscleGroup: 'Core',
      difficulty: 'Intermediate',
      caloriesBurned: 11,
      icon: '🏔️',
    ),
    const Exercise(
      id: '14',
      name: 'Yoga',
      description:
          'Mind-body practice. Flow through poses for flexibility, strength, and mindfulness.',
      muscleGroup: 'Full Body',
      difficulty: 'Beginner',
      caloriesBurned: 5,
      icon: '🧘',
    ),
    const Exercise(
      id: '15',
      name: 'Rowing',
      description:
          'Full body cardio and strength. Use rowing machine or row on water for power.',
      muscleGroup: 'Full Body',
      difficulty: 'Intermediate',
      caloriesBurned: 19,
      icon: '🚣',
    ),
  ];

  static int getTotalCaloriesToday() => 487;

  static int getWorkoutsCompletedToday() => 3;

  static int getCurrentStreak() => 12;

  // Simple in-memory mock workouts for web fallback
  // Simple in-memory mock workouts for web fallback
  static final List<Workout> mockWorkouts = [];

  // Notifier to allow UI to react to changes in mock workouts
  static final ValueNotifier<int> workoutsVersion = ValueNotifier<int>(0);

  static void addMockWorkout(Workout w) {
    mockWorkouts.add(w);
    workoutsVersion.value++;
    _saveMockWorkouts();
  }

  static void removeMockWorkout(String id) {
    mockWorkouts.removeWhere((w) => w.id == id);
    workoutsVersion.value++;
    _saveMockWorkouts();
  }

  static List<Workout> getMockWorkoutsForUser(String userId) {
    if (userId.isEmpty) return mockWorkouts;

    // Return workouts created for this user plus any global demo-user workouts
    return mockWorkouts
        .where((w) => w.userId == userId || w.userId == 'web_demo_user')
        .toList();
  }

  /// Get all available workouts for a user (merged seeded + created)
  static List<Workout> getAllWorkoutsForUser(String userId) {
    final uid = userId.isNotEmpty ? userId : 'web_demo_user';
    // Return workouts for this user and any seeded workouts for web_demo_user
    return mockWorkouts
        .where((w) => w.userId == uid || w.userId == 'web_demo_user')
        .toList();
  }

  static const _prefsKey = 'mock_workouts_json';

  static Future<void> _saveMockWorkouts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = mockWorkouts.map((w) => w.toJson()).toList();
      prefs.setString(_prefsKey, jsonEncode(list));
    } catch (_) {
      // ignore persistence errors on web
    }
  }

  static Future<void> loadMockWorkouts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as List<dynamic>;
      mockWorkouts.clear();
      for (final item in decoded) {
        try {
          mockWorkouts.add(
            Workout.fromJson(Map<String, dynamic>.from(item as Map)),
          );
        } catch (_) {
          // skip invalid entries
        }
      }
    } catch (_) {
      // ignore load errors
    }
  }

  static Future<void> populateDefaultWorkoutsIfNeeded(String userId) async {
    // Ensure persisted workouts are loaded first
    if (mockWorkouts.isNotEmpty) return;

    // If userId is empty, use global seed
    final uid = userId.isNotEmpty ? userId : 'web_demo_user';

    // Create a few default workouts mirroring SeedService
    final defaults = [
      Workout(
        id: _uuid.v4(),
        userId: uid,
        name: 'Upper Body Day',
        description: 'Focus on chest, shoulders, and back exercises',
        exerciseIds: ['1', '6', '9'],
        scheduledDays: ['Monday', 'Thursday'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Workout(
        id: _uuid.v4(),
        userId: uid,
        name: 'Lower Body Day',
        description: 'Focus on legs and glutes',
        exerciseIds: ['2', '8', '11'],
        scheduledDays: ['Tuesday', 'Friday'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Workout(
        id: _uuid.v4(),
        userId: uid,
        name: 'Cardio & Core',
        description: 'Full body cardio with core strengthening',
        exerciseIds: ['3', '4', '13', '7'],
        scheduledDays: ['Wednesday', 'Saturday'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
      Workout(
        id: _uuid.v4(),
        userId: uid,
        name: 'Flexibility & Recovery',
        description: 'Yoga and stretching for recovery',
        exerciseIds: ['10', '14'],
        scheduledDays: ['Sunday'],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    ];

    mockWorkouts.addAll(defaults);
    await _saveMockWorkouts();
  }
}
