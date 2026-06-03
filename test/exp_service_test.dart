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

    test('planning EXP increases with farther scheduled time', () {
      final createdAt = DateTime(2026, 1, 1, 8);
      final shortPlan = _task(
        createdAt,
        createdAt.add(const Duration(hours: 2)),
      );
      final longPlan = _task(createdAt, createdAt.add(const Duration(days: 3)));

      expect(
        service.planningBaseExp(longPlan),
        greaterThan(service.planningBaseExp(shortPlan)),
      );
      expect(service.planningBaseExp(longPlan), lessThanOrEqualTo(60));
    });

    test('uses difficulty as 1x/2x/3x multiplier', () {
      expect(service.difficultyMultiplier(TaskDifficulty.easy), 1);
      expect(service.difficultyMultiplier(TaskDifficulty.medium), 2);
      expect(service.difficultyMultiplier(TaskDifficulty.hard), 3);
    });

    test('reduces EXP gently when completed late', () {
      final createdAt = DateTime(2026, 1, 1, 8);
      final scheduledAt = DateTime(2026, 1, 1, 12);
      final task = _task(
        createdAt,
        scheduledAt,
        difficulty: TaskDifficulty.hard,
      );
      final base = service.baseExp(task);

      expect(service.expectedExp(task, scheduledAt), base);
      expect(
        service.expectedExp(task, scheduledAt.add(const Duration(hours: 3))),
        (base * 0.7).round(),
      );
      expect(
        service.expectedExp(task, scheduledAt.add(const Duration(days: 2))),
        (base * 0.4).round(),
      );
    });

    test('returns 0 EXP for tasks planned less than 2 hours ahead', () {
      final createdAt = DateTime(2026, 1, 1, 8);
      final scheduledAt = createdAt.add(const Duration(minutes: 90));
      final task = _task(
        createdAt,
        scheduledAt,
        difficulty: TaskDifficulty.hard,
      );

      expect(service.expectedExp(task, scheduledAt), 0);
    });

    test('calculates profile levels from total EXP', () {
      expect(const Profile.empty().level, 1);
      expect(const Profile(totalExp: 99, completedTaskCount: 0).level, 1);
      expect(const Profile(totalExp: 100, completedTaskCount: 0).level, 2);
      expect(const Profile(totalExp: 250, completedTaskCount: 0).level, 3);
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
