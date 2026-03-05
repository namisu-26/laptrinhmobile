import 'package:flutter/material.dart';
import 'package:myapp/services/localization_service.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:myapp/services/database_service.dart';
import 'package:myapp/services/mock_data.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:myapp/models/workout.dart';
import 'package:myapp/core/constants.dart';

class WorkoutManagementScreen extends StatefulWidget {
  const WorkoutManagementScreen({super.key});

  @override
  WorkoutManagementScreenState createState() => WorkoutManagementScreenState();
}

class WorkoutManagementScreenState extends State<WorkoutManagementScreen> {
  final DatabaseServiceImpl _db = DatabaseServiceImpl();
  late Future<List<Workout>> _workoutsFuture;
  late String _userId;

  @override
  void initState() {
    super.initState();
    _initializeWorkouts();
  }

  void _initializeWorkouts() {
    _userId = '';
    _workoutsFuture = _loadWorkouts();
  }

  Future<List<Workout>> _loadWorkouts() async {
    _userId = await AuthService.getCurrentUserId() ?? '';
    if (kIsWeb) {
      // On web: get merged list (seeded + created)
      return MockData.getAllWorkoutsForUser(_userId);
    }
    return await _db.getAllUserWorkouts(_userId);
  }

  void _refreshWorkouts() {
    setState(() {
      _workoutsFuture = _loadWorkouts();
    });
  }

  Future<void> _deleteWorkout(String workoutId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(LocalizationService.get('delete_confirm')),
        content: Text(LocalizationService.get('delete_confirm_message')),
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
      if (kIsWeb) {
        MockData.removeMockWorkout(workoutId);
      } else {
        await _db.deleteWorkout(workoutId);
      }
      _refreshWorkouts();
    }
  }

  void _openCreateWorkoutDialog() async {
    // Get fresh user ID before opening dialog
    final freshUserId = await AuthService.getCurrentUserId() ?? 'web_demo_user';

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => _CreateWorkoutDialog(
          userId: freshUserId,
          db: _db,
          onWorkoutCreated: () {
            _refreshWorkouts();
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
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

          if (workouts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.fitness_center,
                    size: 64,
                    color: AppColors.grey,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    LocalizationService.get('no_workouts'),
                    style: const TextStyle(color: AppColors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: workouts.length,
            itemBuilder: (context, index) {
              final workout = workouts[index];
              return Card(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                child: ListTile(
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      '/workout',
                      arguments: {'workoutId': workout.id},
                    );
                  },
                  title: Text(
                    workout.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        workout.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: workout.scheduledDays.map((day) {
                          return Chip(
                            label: Text(
                              LocalizationService.get(day.toLowerCase()),
                            ),
                            visualDensity: VisualDensity.compact,
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: Text(LocalizationService.get('delete_workout')),
                        onTap: () => _deleteWorkout(workout.id),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openCreateWorkoutDialog,
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _CreateWorkoutDialog extends StatefulWidget {
  final String userId;
  final DatabaseServiceImpl db;
  final VoidCallback onWorkoutCreated;

  const _CreateWorkoutDialog({
    required this.userId,
    required this.db,
    required this.onWorkoutCreated,
  });

  @override
  State<_CreateWorkoutDialog> createState() => _CreateWorkoutDialogState();
}

class _CreateWorkoutDialogState extends State<_CreateWorkoutDialog> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final Set<String> _selectedExerciseIds = {};
  final Set<String> _selectedDays = {};
  bool _isCreating = false;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createWorkout() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tên bài tập')),
      );
      return;
    }

    if (_selectedExerciseIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ít nhất 1 bài tập')),
      );
      return;
    }

    if (_selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn ít nhất 1 ngày')),
      );
      return;
    }

    setState(() {
      _isCreating = true;
    });

    try {
      if (kIsWeb) {
        // Create a mock workout in memory for web fallback
        final id = const Uuid().v4();
        // Use consistent userId: passed userId or fallback to web_demo_user
        final userId = widget.userId.isNotEmpty
            ? widget.userId
            : 'web_demo_user';

        final mockWorkout = Workout(
          id: id,
          userId: userId,
          name: _nameController.text,
          description: _descriptionController.text,
          exerciseIds: _selectedExerciseIds.toList(),
          scheduledDays: _selectedDays.toList(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        MockData.addMockWorkout(mockWorkout);

        if (mounted) {
          Navigator.pop(context);
          widget.onWorkoutCreated();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tạo bài tập thành công!')),
          );
        }
        return;
      }

      final newWorkout = await widget.db.createWorkout(
        widget.userId,
        _nameController.text,
        _descriptionController.text,
        _selectedExerciseIds.toList(),
        _selectedDays.toList(),
      );

      if (newWorkout == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Lỗi: Không thể tạo bài tập')),
          );
          setState(() {
            _isCreating = false;
          });
        }
        return;
      }

      if (mounted) {
        Navigator.pop(context);
        widget.onWorkoutCreated();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tạo bài tập thành công!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
        setState(() {
          _isCreating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                LocalizationService.get('create_workout'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: LocalizationService.get('workout_name'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppBorderRadius.md),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: LocalizationService.get('workout_description'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppBorderRadius.md),
                  ),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                LocalizationService.get('select_exercises'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: MockData.exercises.map((exercise) {
                  final isSelected = _selectedExerciseIds.contains(exercise.id);
                  return FilterChip(
                    label: Text(exercise.name),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedExerciseIds.add(exercise.id);
                        } else {
                          _selectedExerciseIds.remove(exercise.id);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                LocalizationService.get('assign_days'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children:
                    [
                      'Monday',
                      'Tuesday',
                      'Wednesday',
                      'Thursday',
                      'Friday',
                      'Saturday',
                      'Sunday',
                    ].map((day) {
                      final isSelected = _selectedDays.contains(day);
                      final dayKey = day.toLowerCase();
                      return FilterChip(
                        label: Text(LocalizationService.get(dayKey)),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedDays.add(day);
                            } else {
                              _selectedDays.remove(day);
                            }
                          });
                        },
                      );
                    }).toList(),
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    onPressed: _isCreating
                        ? null
                        : () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.grey,
                    ),
                    child: Text(LocalizationService.get('cancel')),
                  ),
                  ElevatedButton(
                    onPressed: _isCreating ? null : _createWorkout,
                    child: _isCreating
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(LocalizationService.get('save_workout')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
