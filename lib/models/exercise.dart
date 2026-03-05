class Exercise {
  final String id;
  final String name;
  final String description;
  final String muscleGroup;
  final String difficulty;
  final int caloriesBurned;
  final String icon;
  final String? createdBy;

  const Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.muscleGroup,
    required this.difficulty,
    required this.caloriesBurned,
    required this.icon,
    this.createdBy,
  });

  Exercise copyWith({
    String? id,
    String? name,
    String? description,
    String? muscleGroup,
    String? difficulty,
    int? caloriesBurned,
    String? icon,
    String? createdBy,
  }) {
    return Exercise(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      difficulty: difficulty ?? this.difficulty,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      icon: icon ?? this.icon,
      createdBy: createdBy ?? this.createdBy,
    );
  }
}