import 'package:boring_tusk/src/models/achievement.dart';
import 'package:boring_tusk/src/models/profile.dart';
import 'package:boring_tusk/src/models/task.dart';
import 'package:boring_tusk/src/services/achievement_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final service = AchievementService();

  test('completed-count achievements unlock from profile count', () {
    final achievements = service.evaluate(
      tasks: const [],
      profile: const Profile(totalExp: 0, completedTaskCount: 5),
    );

    expect(_byId(achievements, 'first-charge').unlocked, isTrue);
    expect(_byId(achievements, 'getting-unstuck').unlocked, isTrue);
    expect(_byId(achievements, 'tusk-veteran').unlocked, isFalse);
  });

  test('planning-ahead achievements unlock from completed task lead time', () {
    final createdAt = DateTime(2026, 1, 1);
    final achievements = service.evaluate(
      tasks: [
        _completedTask(
          createdAt: createdAt,
          scheduledAt: createdAt.add(const Duration(days: 8)),
        ),
      ],
      profile: const Profile(totalExp: 0, completedTaskCount: 1),
    );

    expect(_byId(achievements, 'big-planner').unlocked, isTrue);
    expect(_byId(achievements, 'deep-commitment').unlocked, isTrue);
  });

  test('hard-task and daily streak achievements unlock', () {
    final createdAt = DateTime(2026, 1, 1);
    final achievements = service.evaluate(
      tasks: List.generate(
        3,
        (index) => _completedTask(
          createdAt: createdAt,
          scheduledAt: createdAt.add(const Duration(hours: 3)),
          difficulty: TaskDifficulty.hard,
        ),
      ),
      profile: const Profile(
        totalExp: 0,
        completedTaskCount: 3,
        dailyStreakCount: 7,
      ),
    );

    expect(_byId(achievements, 'hard-headed').unlocked, isTrue);
    expect(_byId(achievements, 'daily-spark').unlocked, isTrue);
    expect(_byId(achievements, 'daily-boar').unlocked, isTrue);
  });
}

Achievement _byId(List<Achievement> achievements, String id) {
  return achievements.firstWhere((achievement) => achievement.id == id);
}

BoringTuskTask _completedTask({
  required DateTime createdAt,
  required DateTime scheduledAt,
  TaskDifficulty difficulty = TaskDifficulty.medium,
}) {
  return BoringTuskTask(
    id: 'task-${scheduledAt.millisecondsSinceEpoch}',
    title: 'Task',
    notes: '',
    scheduledAt: scheduledAt,
    createdAt: createdAt,
    difficulty: difficulty,
    status: TaskStatus.completed,
    completedAt: scheduledAt,
    awardedExp: 1,
  );
}
