import 'package:flutter/material.dart';
import 'package:myapp/services/localization_service.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:myapp/services/database_service.dart';
import 'package:myapp/services/mock_data.dart';
import 'package:flutter/foundation.dart';
import 'package:myapp/widgets/stat_card.dart';
import 'package:myapp/widgets/completed_workout_card.dart';
import 'package:myapp/core/constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final DatabaseServiceImpl _db = DatabaseServiceImpl();
  late String _userId;
  late Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = _initializeData();
  }

  @override
  void didUpdateWidget(HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Refresh data when widget updates (e.g., after returning from workout)
    _initFuture = _initializeData();
  }

  Future<void> _initializeData() async {
    _userId = await AuthService.getCurrentUserId() ?? '';
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(LocalizationService.get('logout_button')),
        content: Text(LocalizationService.get('are_you_sure_logout')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(LocalizationService.get('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(LocalizationService.get('yes')),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await AuthService.logout();
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // full-width red background with white border and styled text
        backgroundColor: Colors.red,
        centerTitle: true,
        title: const Text(
          'body gym',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        // add white border around the entire app bar
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: Colors.white, width: 2),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(0)),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: _handleLogout),
        ],
      ),
      body: FutureBuilder<void>(
        future: _initFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          return SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LocalizationService.get('fitness_overview'),
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.grey,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    FutureBuilder<int>(
                      future: kIsWeb
                          ? Future.value(MockData.getTotalCaloriesToday())
                          : _db.getTotalCaloriesToday(_userId),
                      builder: (context, snapshot) {
                        return StatCard(
                          title: LocalizationService.get('calories_burned'),
                          value:
                              '${snapshot.data ?? 0} ${LocalizationService.get('kcal')}',
                          icon: '🔥',
                          backgroundColor: AppColors.primary,
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FutureBuilder<int>(
                      future: kIsWeb
                          ? Future.value(MockData.getWorkoutsCompletedToday())
                          : _db.getWorkoutsCompletedToday(_userId),
                      builder: (context, snapshot) {
                        return StatCard(
                          title: LocalizationService.get('workouts_today'),
                          value:
                              '${snapshot.data ?? 0} ${LocalizationService.get('done')}',
                          icon: '✅',
                          backgroundColor: AppColors.secondary,
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FutureBuilder<int>(
                      future: kIsWeb
                          ? Future.value(MockData.getCurrentStreak())
                          : _db.getStreakCount(_userId),
                      builder: (context, snapshot) {
                        return StatCard(
                          title: LocalizationService.get('current_streak'),
                          value:
                              '${snapshot.data ?? 0} ${LocalizationService.get('days')}',
                          icon: '🔥',
                          backgroundColor: AppColors.accent,
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      LocalizationService.get('quick_actions'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    InkWell(
                      onTap: () async {
                        try {
                          if (kIsWeb) {
                            // On web: get merged list of seeded + created workouts
                            final webWorkouts = MockData.getAllWorkoutsForUser(
                              _userId,
                            );
                            if (webWorkouts.isNotEmpty) {
                              if (mounted) {
                                Navigator.of(context).pushNamed(
                                  '/workout',
                                  arguments: {'workoutId': webWorkouts[0].id},
                                );
                              }
                              return;
                            }

                            // No workouts available
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Vui lòng tạo bài tập trước'),
                                ),
                              );
                            }
                            return;
                          }

                          // Non-web: try to load user workouts from DB
                          final workouts = await _db.getAllUserWorkouts(
                            _userId,
                          );
                          if (workouts.isEmpty) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Vui lòng tạo bài tập trước'),
                                ),
                              );
                            }
                          } else {
                            if (mounted) {
                              Navigator.of(context).pushNamed(
                                '/workout',
                                arguments: {'workoutId': workouts[0].id},
                              );
                            }
                          }
                        } catch (e) {
                          // Fallback: allow starting a mock workout so UX isn't blocked
                          if (mounted) {
                            Navigator.of(context).pushNamed(
                              '/workout',
                              arguments: {'workoutId': 'mock_workout'},
                            );
                          }
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(
                            AppBorderRadius.md,
                          ),
                          gradient: const LinearGradient(
                            begin: Alignment(1, 1),
                            end: Alignment(-1, -1),
                            colors: [AppColors.primary, AppColors.secondary],
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        width: double.infinity,
                        child: Center(
                          child: Text(
                            LocalizationService.get('start_new_workout'),
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      LocalizationService.get('workout_history'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.dark,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    FutureBuilder<List>(
                      future: kIsWeb
                          ? Future.value(<dynamic>[])
                          : _db.getCompletedWorkoutHistory(_userId, limit: 5),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final completedWorkouts = snapshot.data ?? [];

                        if (completedWorkouts.isEmpty) {
                          return Center(
                            child: Text(
                              LocalizationService.get('no_completed_workouts'),
                              style: const TextStyle(color: AppColors.grey),
                            ),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: completedWorkouts.length,
                          itemBuilder: (context, index) {
                            final workout = completedWorkouts[index];
                            return CompletedWorkoutCard(
                              completedWorkout: workout,
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
