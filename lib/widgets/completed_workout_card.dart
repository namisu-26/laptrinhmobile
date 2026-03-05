import 'package:flutter/material.dart';
import 'package:myapp/models/completed_workout.dart';
import 'package:myapp/services/localization_service.dart';
import 'package:myapp/core/constants.dart';
import 'package:intl/intl.dart';

class CompletedWorkoutCard extends StatelessWidget {
  final CompletedWorkout completedWorkout;

  const CompletedWorkoutCard({super.key, required this.completedWorkout});

  String _formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  LocalizationService.get('completed_at'),
                  style: const TextStyle(fontSize: 12, color: AppColors.grey),
                ),
                Text(
                  _formatDate(completedWorkout.completedAt),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '🔥 ${completedWorkout.totalCalories} ${LocalizationService.get('kcal')}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '⏱️ ${LocalizationService.formatTime(completedWorkout.totalTime)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '✅ ${completedWorkout.exercisesCompleted}/${completedWorkout.totalExercises}',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '🔥 ${completedWorkout.streak} ${LocalizationService.get('day_streak')}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
