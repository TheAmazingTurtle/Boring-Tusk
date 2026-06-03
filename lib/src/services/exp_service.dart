import '../models/profile.dart';
import '../models/task.dart';

class ExpService {
  static const minimumLeadTime = Duration(hours: 2);

  bool isEligible(BoringTuskTask task) {
    return task.scheduledAt.difference(task.createdAt) >= minimumLeadTime;
  }

  int baseExp(TaskDifficulty difficulty) {
    switch (difficulty) {
      case TaskDifficulty.easy:
        return 10;
      case TaskDifficulty.medium:
        return 25;
      case TaskDifficulty.hard:
        return 50;
    }
  }

  int expectedExp(BoringTuskTask task, DateTime completedAt) {
    if (!isEligible(task)) {
      return 0;
    }

    final base = baseExp(task.difficulty);
    if (!completedAt.isAfter(task.scheduledAt)) {
      return base;
    }

    final lateBy = completedAt.difference(task.scheduledAt);
    if (lateBy <= const Duration(hours: 24)) {
      return (base * 0.7).round();
    }

    return (base * 0.4).round();
  }

  Profile applyCompletion(Profile profile, int awardedExp) {
    return profile.copyWith(
      totalExp: profile.totalExp + awardedExp,
      completedTaskCount: profile.completedTaskCount + 1,
      streakCount: profile.streakCount + 1,
    );
  }
}
