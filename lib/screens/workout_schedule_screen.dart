import 'package:flutter/material.dart';
import 'package:myapp/services/localization_service.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:myapp/services/database_service.dart';
import 'package:myapp/models/workout.dart';
import 'package:myapp/core/constants.dart';

class WorkoutScheduleScreen extends StatefulWidget {
  const WorkoutScheduleScreen({super.key});

  @override
  WorkoutScheduleScreenState createState() => WorkoutScheduleScreenState();
}

class WorkoutScheduleScreenState extends State<WorkoutScheduleScreen> {
  final DatabaseServiceImpl _db = DatabaseServiceImpl();
  late Future<List<Workout>> _workoutsFuture;
  int _selectedDayIndex = 0;
  late String _userId;

  final List<String> _dayNames = [
    'sunday',
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
  ];

  @override
  void initState() {
    super.initState();
    _workoutsFuture = _initializeWorkouts();
  }

  Future<List<Workout>> _initializeWorkouts() async {
    _userId = await AuthService.getCurrentUserId() ?? '';
    return await _db.getAllUserWorkouts(_userId);
  }

  String _getDayDisplayName(int index) {
    return LocalizationService.get(_dayNames[index]);
  }

  @override
  Widget build(BuildContext context) {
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
      body: FutureBuilder<List<Workout>>(
        future: _workoutsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final workouts = snapshot.data ?? [];

          return Column(
            children: [
              // Day selector
              SizedBox(
                height: 60,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: 7,
                  itemBuilder: (context, index) {
                    final isSelected = _selectedDayIndex == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedDayIndex = index;
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.lightGrey,
                          borderRadius: BorderRadius.circular(
                            AppBorderRadius.md,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            _getDayDisplayName(index).substring(0, 3),
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppColors.white
                                  : AppColors.dark,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Workouts for selected day
              Expanded(
                child: Builder(
                  builder: (context) {
                    final dayName = _dayNames[_selectedDayIndex];
                    final workoutsForDay = workouts
                        .where(
                          (w) => w.scheduledDays.any(
                            (d) => d.toLowerCase() == dayName.toLowerCase(),
                          ),
                        )
                        .toList();

                    if (workoutsForDay.isEmpty) {
                      return Center(
                        child: Text(
                          LocalizationService.get('no_workouts_today'),
                          style: const TextStyle(color: AppColors.grey),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      itemCount: workoutsForDay.length,
                      itemBuilder: (context, index) {
                        final workout = workoutsForDay[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: ListTile(
                            title: Text(
                              workout.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              workout.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.arrow_forward),
                              onPressed: () {
                                Navigator.of(context).pushNamed(
                                  '/workout',
                                  arguments: {'workoutId': workout.id},
                                );
                              },
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
