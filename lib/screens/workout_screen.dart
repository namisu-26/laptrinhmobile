import 'package:flutter/material.dart';
import 'dart:async';
import 'package:myapp/models/exercise.dart';
import 'package:myapp/services/mock_data.dart';
import 'package:myapp/services/database_service.dart';
import 'package:myapp/models/workout.dart';
import 'package:flutter/foundation.dart';
import 'package:myapp/services/localization_service.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:myapp/widgets/workout_timer.dart';
import 'package:myapp/widgets/workout_progress_bar.dart';
import 'package:myapp/widgets/exercise_progress_card.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  late List<Exercise> exercises;
  late int currentExerciseIndex;
  late int elapsedSeconds;
  late Timer? _timer;
  late int totalCalories;
  late String workoutId;
  bool isLoading = true;
  bool _routeArgsLoaded = false;

  @override
  void initState() {
    super.initState();
    // Do not access InheritedWidgets or ModalRoute from initState.
    // Route arguments are available in didChangeDependencies.
    exercises = [];
    currentExerciseIndex = 0;
    elapsedSeconds = 0;
    totalCalories = 0;
    _timer = null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_routeArgsLoaded) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      workoutId = args?['workoutId'] ?? '';
      _routeArgsLoaded = true;
      _initializeWorkout();
    }
  }

  Future<void> _initializeWorkout() async {
    setState(() {
      isLoading = true;
    });

    try {
      Workout? selected;

      if (workoutId.isNotEmpty) {
        if (kIsWeb) {
          // On web: find workout in merged list of seeded + created
          final userId =
              await AuthService.getCurrentUserId() ?? 'web_demo_user';
          final allWorkouts = MockData.getAllWorkoutsForUser(userId);
          try {
            selected = allWorkouts.firstWhere((w) => w.id == workoutId);
          } catch (_) {
            // Not found, use first available
            selected = allWorkouts.isNotEmpty ? allWorkouts.first : null;
          }
        } else {
          selected = await DatabaseServiceImpl().getWorkoutById(workoutId);
        }
      }

      if (selected != null) {
        // map exerciseIds to Exercise objects from MockData
        final mapped = <Exercise>[];
        for (final id in selected.exerciseIds) {
          try {
            final ex = MockData.exercises.firstWhere((e) => e.id == id);
            mapped.add(ex);
          } catch (_) {
            // ignore missing exercise id
          }
        }
        // if mapping produced none, fallback to available mock exercises
        exercises = mapped.isNotEmpty ? mapped : MockData.exercises;
      } else {
        exercises = MockData.exercises;
      }

      currentExerciseIndex = 0;
      elapsedSeconds = 0;
      totalCalories = 0;
      _timer = null;

      if (exercises.isNotEmpty) {
        _startTimer();
      }
    } catch (e) {
      exercises = MockData.exercises;
    } finally {
      if (mounted)
        setState(() {
          isLoading = false;
        });
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        elapsedSeconds++;
      });
    });
  }

  void _pauseTimer() {
    if (_timer != null && _timer!.isActive) {
      _timer!.cancel();
      _timer = null;
    }
  }

  // ignore: unused_element
  void _resumeTimer() {
    if (_timer == null || !_timer!.isActive) {
      _startTimer();
    }
  }

  void _completeExercise() {
    totalCalories += exercises[currentExerciseIndex].caloriesBurned;

    if (currentExerciseIndex < exercises.length - 1) {
      setState(() {
        currentExerciseIndex++;
        elapsedSeconds = 0;
      });
    } else {
      _finishWorkout();
    }
  }

  void _skipExercise() {
    if (currentExerciseIndex < exercises.length - 1) {
      setState(() {
        currentExerciseIndex++;
        elapsedSeconds = 0;
      });
    } else {
      _finishWorkout();
    }
  }

  void _finishWorkout() {
    _pauseTimer();
    Navigator.of(context).pushReplacementNamed(
      '/workout-summary',
      arguments: {
        'workoutId': workoutId,
        'totalTime': elapsedSeconds,
        'totalCalories': totalCalories,
        'exercisesCompleted': currentExerciseIndex + 1,
        'totalExercises': exercises.length,
      },
    );
  }

  void _showFinishConfirmation() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(LocalizationService.get('finish_workout')),
          content: Text(LocalizationService.get('are_you_sure')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(LocalizationService.get('cancel')),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _finishWorkout();
              },
              child: Text(
                LocalizationService.get('yes'),
                style: const TextStyle(color: Color(0xFFE53935)),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _pauseTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.red,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          ),
          title: const Text(
            'body gym',
            style: TextStyle(
              color: Colors.black,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          shape: const RoundedRectangleBorder(
            side: BorderSide(color: Colors.white, width: 2),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(0)),
          ),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (exercises.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.red,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          ),
          title: const Text(
            'body gym',
            style: TextStyle(
              color: Colors.black,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          shape: const RoundedRectangleBorder(
            side: BorderSide(color: Colors.white, width: 2),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(0)),
          ),
        ),
        body: Center(
          child: Text(LocalizationService.get('empty_exercise_list')),
        ),
      );
    }

    Exercise currentExercise = exercises[currentExerciseIndex];

    return WillPopScope(
      onWillPop: () async {
        _pauseTimer();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.red,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
          ),
          title: const Text(
            'body gym',
            style: TextStyle(
              color: Colors.black,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          shape: const RoundedRectangleBorder(
            side: BorderSide(color: Colors.white, width: 2),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(0)),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Progress Bar
                  WorkoutProgressBar(
                    currentIndex: currentExerciseIndex,
                    totalExercises: exercises.length,
                  ),
                  const SizedBox(height: 32),

                  // Timer
                  WorkoutTimer(
                    seconds: elapsedSeconds,
                    label: LocalizationService.get('elapsed_time'),
                  ),
                  const SizedBox(height: 32),

                  // Exercise Card
                  ExerciseProgressCard(
                    exercise: currentExercise,
                    onComplete: _completeExercise,
                    onSkip: _skipExercise,
                  ),
                  const SizedBox(height: 24),

                  // Finish Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _showFinishConfirmation,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(
                          color: Color(0xFFE53935),
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        LocalizationService.get('finish_workout'),
                        style: const TextStyle(
                          color: Color(0xFFE53935),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
