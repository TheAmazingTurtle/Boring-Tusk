import 'dart:math' as math;

import '../models/profile.dart';
import '../models/task.dart';

class ExpService {
  static const minimumLeadTime = Duration(hours: 2);

  bool isEligible(BoringTuskTask task) {
    return task.scheduledAt.difference(task.createdAt) >= minimumLeadTime;
  }

  int planningBaseExp(BoringTuskTask task) {
    if (!isEligible(task)) {
      return 0;
    }

    final leadHours =
        task.scheduledAt.difference(task.createdAt).inMinutes / 60;
    return math.min(60, 10 + (12 * math.log(leadHours / 2)).round());
  }

  int difficultyMultiplier(TaskDifficulty difficulty) {
    switch (difficulty) {
      case TaskDifficulty.easy:
        return 1;
      case TaskDifficulty.medium:
        return 2;
      case TaskDifficulty.hard:
        return 3;
    }
  }

  int baseExp(BoringTuskTask task) {
    return planningBaseExp(task) * difficultyMultiplier(task.difficulty);
  }

  int expectedExp(BoringTuskTask task, DateTime completedAt) {
    if (!isEligible(task)) {
      return 0;
    }

    final base = baseExp(task);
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
    );
  }
}
