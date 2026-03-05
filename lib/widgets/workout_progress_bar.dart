import 'package:flutter/material.dart';
import 'package:myapp/services/localization_service.dart';

class WorkoutProgressBar extends StatelessWidget {
  final int currentIndex;
  final int totalExercises;

  const WorkoutProgressBar({
    super.key,
    required this.currentIndex,
    required this.totalExercises,
  });

  @override
  Widget build(BuildContext context) {
    double progress = totalExercises > 0 ? (currentIndex + 1) / totalExercises : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${LocalizationService.get('exercise')} ${currentIndex + 1} ${LocalizationService.get('of')} $totalExercises',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF212121),
              ),
            ),
            Text(
              '${(progress * 100).toStringAsFixed(0)}%',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF21BDCA),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: const Color(0xFFE8E8E8),
            valueColor: AlwaysStoppedAnimation<Color>(
              progress < 0.5
                  ? const Color(0xFF21BDCA)
                  : progress < 0.8
                      ? const Color(0xFF39A606)
                      : const Color(0xFFFF9800),
            ),
          ),
        ),
      ],
    );
  }
}