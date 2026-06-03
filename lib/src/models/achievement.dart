enum AchievementTrack {
  completedTasks,
  planningAhead,
  difficulty,
  dailyStreak;

  String get label {
    switch (this) {
      case AchievementTrack.completedTasks:
        return 'Completed Tasks';
      case AchievementTrack.planningAhead:
        return 'Planning Ahead';
      case AchievementTrack.difficulty:
        return 'Difficulty';
      case AchievementTrack.dailyStreak:
        return 'Daily Streak';
    }
  }
}

class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.track,
    required this.unlocked,
  });

  final String id;
  final String title;
  final String description;
  final AchievementTrack track;
  final bool unlocked;
}
