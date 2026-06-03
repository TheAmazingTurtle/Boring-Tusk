import 'package:boring_tusk/src/models/profile.dart';
import 'package:boring_tusk/src/models/task.dart';
import 'package:boring_tusk/src/services/exp_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExpService', () {
    final service = ExpService();

    test('requires at least 2 hours of lead time for EXP eligibility', () {
      final createdAt = DateTime(2026, 1, 1, 8);

      expect(
        service.isEligible(
          _task(createdAt, createdAt.add(const Duration(minutes: 119))),
        ),
        isFalse,
      );
      expect(
        service.isEligible(
          _task(createdAt, createdAt.add(const Duration(hours: 2))),
        ),
        isTrue,
      );
    });

    test('awards base EXP by difficulty', () {
      expect(service.baseExp(TaskDifficulty.easy), 10);
      expect(service.baseExp(TaskDifficulty.medium), 25);
      expect(service.baseExp(TaskDifficulty.hard), 50);
    });

    test('reduces EXP gently when completed late', () {
      final createdAt = DateTime(2026, 1, 1, 8);
      final scheduledAt = DateTime(2026, 1, 1, 12);
      final task = _task(
        createdAt,
        scheduledAt,
        difficulty: TaskDifficulty.hard,
      );

      expect(service.expectedExp(task, scheduledAt), 50);
      expect(
        service.expectedExp(task, scheduledAt.add(const Duration(hours: 3))),
        35,
      );
      expect(
        service.expectedExp(task, scheduledAt.add(const Duration(days: 2))),
        20,
      );
    });

    test('calculates profile levels from total EXP', () {
      expect(const Profile.empty().level, 1);
      expect(
        const Profile(
          totalExp: 99,
          streakCount: 0,
          completedTaskCount: 0,
        ).level,
        1,
      );
      expect(
        const Profile(
          totalExp: 100,
          streakCount: 0,
          completedTaskCount: 0,
        ).level,
        2,
      );
      expect(
        const Profile(
          totalExp: 250,
          streakCount: 0,
          completedTaskCount: 0,
        ).level,
        3,
      );
    });
  });
}

BoringTuskTask _task(
  DateTime createdAt,
  DateTime scheduledAt, {
  TaskDifficulty difficulty = TaskDifficulty.medium,
}) {
  return BoringTuskTask(
    id: 'task-id',
    title: 'Do taxes',
    notes: '',
    scheduledAt: scheduledAt,
    createdAt: createdAt,
    difficulty: difficulty,
    status: TaskStatus.pending,
    awardedExp: 0,
  );
}
