import 'package:boring_tusk/src/models/profile.dart';
import 'package:boring_tusk/src/models/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('task JSON defaults canceled fields for existing data', () {
    final task = BoringTuskTask.fromJson({
      'id': 'old-task',
      'title': 'Old chore',
      'notes': '',
      'scheduledAt': DateTime(2026, 1, 1, 12).toIso8601String(),
      'createdAt': DateTime(2026, 1, 1, 8).toIso8601String(),
      'difficulty': TaskDifficulty.medium.name,
      'status': TaskStatus.pending.name,
      'goalId': 'ignored-old-goal',
      'awardedExp': 0,
    });

    expect(task.canceledAt, isNull);
    expect(task.cancellationReason, isNull);
    expect(task.status, TaskStatus.pending);
  });

  test('old profile JSON with streakCount loads safely', () {
    final profile = Profile.fromJson({
      'totalExp': 40,
      'streakCount': 99,
      'completedTaskCount': 4,
    });

    expect(profile.totalExp, 40);
    expect(profile.completedTaskCount, 4);
    expect(profile.dailyStreakCount, 0);
  });
}
