class Workout {
  final String id;
  final String userId;
  final String name;
  final String description;
  final List<String> exerciseIds;
  final List<String> scheduledDays;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Workout({
    required this.id,
    required this.userId,
    required this.name,
    required this.description,
    required this.exerciseIds,
    required this.scheduledDays,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'description': description,
      'exerciseIds': exerciseIds.join(','),
      'scheduledDays': scheduledDays.join(','),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      exerciseIds: (json['exerciseIds'] as String).split(',').where((e) => e.isNotEmpty).toList(),
      scheduledDays: (json['scheduledDays'] as String).split(',').where((e) => e.isNotEmpty).toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Workout copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    List<String>? exerciseIds,
    List<String>? scheduledDays,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Workout(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      exerciseIds: exerciseIds ?? this.exerciseIds,
      scheduledDays: scheduledDays ?? this.scheduledDays,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}