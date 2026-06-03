import '../models/achievement.dart';
import '../models/profile.dart';
import '../models/task.dart';

class AchievementService {
  List<Achievement> evaluate({
    required List<BoringTuskTask> tasks,
    required Profile profile,
  }) {
    final completed = tasks.where((task) => task.isCompleted).toList();
    final hardCompletions = completed
        .where((task) => task.difficulty == TaskDifficulty.hard)
        .length;

    bool hasPlannedAtLeast(Duration duration) {
      return completed.any(
        (task) => task.scheduledAt.difference(task.createdAt) >= duration,
      );
    }

    return [
      Achievement(
        id: 'first-charge',
        title: 'First Charge',
        description: 'Complete 1 task.',
        track: AchievementTrack.completedTasks,
        unlocked: profile.completedTaskCount >= 1,
      ),
      Achievement(
        id: 'getting-unstuck',
        title: 'Getting Unstuck',
        description: 'Complete 5 tasks.',
        track: AchievementTrack.completedTasks,
        unlocked: profile.completedTaskCount >= 5,
      ),
      Achievement(
        id: 'tusk-veteran',
        title: 'Tusk Veteran',
        description: 'Complete 25 tasks.',
        track: AchievementTrack.completedTasks,
        unlocked: profile.completedTaskCount >= 25,
      ),
      Achievement(
        id: 'big-planner',
        title: 'Big Planner',
        description: 'Complete a task planned 24 hours ahead.',
        track: AchievementTrack.planningAhead,
        unlocked: hasPlannedAtLeast(const Duration(hours: 24)),
      ),
      Achievement(
        id: 'deep-commitment',
        title: 'Deep Commitment',
        description: 'Complete a task planned 7 days ahead.',
        track: AchievementTrack.planningAhead,
        unlocked: hasPlannedAtLeast(const Duration(days: 7)),
      ),
      Achievement(
        id: 'hard-headed',
        title: 'Hard-Headed',
        description: 'Complete 3 hard tasks.',
        track: AchievementTrack.difficulty,
        unlocked: hardCompletions >= 3,
      ),
      Achievement(
        id: 'daily-spark',
        title: 'Daily Spark',
        description: 'Reach a daily streak of 3.',
        track: AchievementTrack.dailyStreak,
        unlocked: profile.dailyStreakCount >= 3,
      ),
      Achievement(
        id: 'daily-boar',
        title: 'Daily Boar',
        description: 'Reach a daily streak of 7.',
        track: AchievementTrack.dailyStreak,
        unlocked: profile.dailyStreakCount >= 7,
      ),
    ];
  }
}
