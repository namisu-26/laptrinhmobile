import 'package:flutter/material.dart';
// ignore: unused_import
import 'package:myapp/services/localization_service.dart';

class WorkoutTimer extends StatelessWidget {
  final int seconds;
  final String label;

  const WorkoutTimer({
    super.key,
    required this.seconds,
    this.label = '',
  });

  String _formatTime(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int secs = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (label.isNotEmpty)
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF888888),
              fontWeight: FontWeight.w500,
            ),
          ),
        if (label.isNotEmpty) const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFF5F5F5),
            border: Border.all(
              color: const Color(0xFF21BDCA),
              width: 3,
            ),
          ),
          child: Text(
            _formatTime(seconds),
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Color(0xFF212121),
              fontFamily: 'Courier',
            ),
          ),
        ),
      ],
    );
  }
}