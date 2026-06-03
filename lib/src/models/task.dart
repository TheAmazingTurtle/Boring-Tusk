enum TaskDifficulty {
  easy,
  medium,
  hard;

  String get label {
    switch (this) {
      case TaskDifficulty.easy:
        return 'Easy';
      case TaskDifficulty.medium:
        return 'Medium';
      case TaskDifficulty.hard:
        return 'Hard';
    }
  }
}

enum TaskStatus { pending, completed }

class BoringTuskTask {
  const BoringTuskTask({
    required this.id,
    required this.title,
    required this.notes,
    required this.scheduledAt,
    required this.createdAt,
    required this.difficulty,
    required this.status,
    required this.awardedExp,
    this.completedAt,
  });

  final String id;
  final String title;
  final String notes;
  final DateTime scheduledAt;
  final DateTime createdAt;
  final TaskDifficulty difficulty;
  final TaskStatus status;
  final DateTime? completedAt;
  final int awardedExp;

  bool get isCompleted => status == TaskStatus.completed;

  BoringTuskTask copyWith({
    String? id,
    String? title,
    String? notes,
    DateTime? scheduledAt,
    DateTime? createdAt,
    TaskDifficulty? difficulty,
    TaskStatus? status,
    DateTime? completedAt,
    int? awardedExp,
  }) {
    return BoringTuskTask(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      createdAt: createdAt ?? this.createdAt,
      difficulty: difficulty ?? this.difficulty,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      awardedExp: awardedExp ?? this.awardedExp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'notes': notes,
      'scheduledAt': scheduledAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'difficulty': difficulty.name,
      'status': status.name,
      'completedAt': completedAt?.toIso8601String(),
      'awardedExp': awardedExp,
    };
  }

  factory BoringTuskTask.fromJson(Map<String, dynamic> json) {
    return BoringTuskTask(
      id: json['id'] as String,
      title: json['title'] as String,
      notes: json['notes'] as String? ?? '',
      scheduledAt: DateTime.parse(json['scheduledAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      difficulty: TaskDifficulty.values.byName(json['difficulty'] as String),
      status: TaskStatus.values.byName(json['status'] as String),
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
      awardedExp: json['awardedExp'] as int? ?? 0,
    );
  }
}
