class CompletedWorkout {
  final String id;
  final String userId;
  final String workoutId;
  final DateTime completedAt;
  final int totalCalories;
  final int totalTime;
  final int exercisesCompleted;
  final int totalExercises;
  final int streak;

  const CompletedWorkout({
    required this.id,
    required this.userId,
    required this.workoutId,
    required this.completedAt,
    required this.totalCalories,
    required this.totalTime,
    required this.exercisesCompleted,
    required this.totalExercises,
    required this.streak,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'workoutId': workoutId,
      'completedAt': completedAt.toIso8601String(),
      'totalCalories': totalCalories,
      'totalTime': totalTime,
      'exercisesCompleted': exercisesCompleted,
      'totalExercises': totalExercises,
      'streak': streak,
    };
  }

  factory CompletedWorkout.fromJson(Map<String, dynamic> json) {
    return CompletedWorkout(
      id: json['id'] as String,
      userId: json['userId'] as String,
      workoutId: json['workoutId'] as String,
      completedAt: DateTime.parse(json['completedAt'] as String),
      totalCalories: json['totalCalories'] as int,
      totalTime: json['totalTime'] as int,
      exercisesCompleted: json['exercisesCompleted'] as int,
      totalExercises: json['totalExercises'] as int,
      streak: json['streak'] as int,
    );
  }

  CompletedWorkout copyWith({
    String? id,
    String? userId,
    String? workoutId,
    DateTime? completedAt,
    int? totalCalories,
    int? totalTime,
    int? exercisesCompleted,
    int? totalExercises,
    int? streak,
  }) {
    return CompletedWorkout(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      workoutId: workoutId ?? this.workoutId,
      completedAt: completedAt ?? this.completedAt,
      totalCalories: totalCalories ?? this.totalCalories,
      totalTime: totalTime ?? this.totalTime,
      exercisesCompleted: exercisesCompleted ?? this.exercisesCompleted,
      totalExercises: totalExercises ?? this.totalExercises,
      streak: streak ?? this.streak,
    );
  }
}