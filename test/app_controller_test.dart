import 'package:boring_tusk/src/models/task.dart';
import 'package:boring_tusk/src/services/app_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  test('completing an eligible task updates task and profile EXP', () async {
    final repository = MemoryTaskRepository();
    final notifications = FakeNotificationService();
    final controller = AppController(
      repository: repository,
      notificationService: notifications,
    );
    await controller.load();

    final scheduledAt = DateTime.now().add(const Duration(hours: 3));
    final task = await controller.addTask(
      title: 'Clean the boring drawer',
      notes: '',
      scheduledAt: scheduledAt,
      difficulty: TaskDifficulty.medium,
    );

    final completed = await controller.completeTask(
      task,
      completedAt: scheduledAt,
    );

    expect(completed.isCompleted, isTrue);
    expect(completed.awardedExp, greaterThan(0));
    expect(controller.profile.totalExp, completed.awardedExp);
    expect(controller.profile.completedTaskCount, 1);
    expect(controller.profile.dailyStreakCount, 1);
    expect(notifications.cancelledTasks, contains(task.id));
  });

  test('ineligible completion does not update daily streak', () async {
    final repository = MemoryTaskRepository();
    final notifications = FakeNotificationService();
    final controller = AppController(
      repository: repository,
      notificationService: notifications,
    );
    await controller.load();

    final task = await controller.addTask(
      title: 'Too soon',
      notes: '',
      scheduledAt: DateTime.now().add(const Duration(minutes: 30)),
      difficulty: TaskDifficulty.hard,
    );

    final completed = await controller.completeTask(
      task,
      completedAt: task.scheduledAt,
    );

    expect(completed.awardedExp, 0);
    expect(controller.profile.dailyStreakCount, 0);
  });

  test('updating notes changes only notes and does not reschedule', () async {
    final repository = MemoryTaskRepository();
    final notifications = FakeNotificationService();
    final controller = AppController(
      repository: repository,
      notificationService: notifications,
    );
    await controller.load();

    final scheduledAt = DateTime.now().add(const Duration(hours: 3));
    final task = await controller.addTask(
      title: 'Old title',
      notes: '',
      scheduledAt: scheduledAt,
      difficulty: TaskDifficulty.easy,
    );

    final updated = await controller.updateTaskNotes(
      task: task,
      notes: 'Bring gloves',
    );

    expect(updated.title, task.title);
    expect(updated.notes, 'Bring gloves');
    expect(updated.scheduledAt, scheduledAt);
    expect(updated.difficulty, task.difficulty);
    expect(updated.status, task.status);
    expect(notifications.cancelledTasks, isEmpty);
    expect(
      notifications.scheduledTasks.where((id) => id == task.id),
      hasLength(1),
    );
  });

  test('canceling requires a reason and archives task', () async {
    final repository = MemoryTaskRepository();
    final notifications = FakeNotificationService();
    final controller = AppController(
      repository: repository,
      notificationService: notifications,
    );
    await controller.load();

    final task = await controller.addTask(
      title: 'Mop floor',
      notes: '',
      scheduledAt: DateTime.now().add(const Duration(hours: 3)),
      difficulty: TaskDifficulty.easy,
    );

    expect(
      () => controller.cancelTask(task, reason: '   '),
      throwsA(isA<ArgumentError>()),
    );

    final canceled = await controller.cancelTask(
      task,
      reason: 'Landlord fixed it first',
    );

    expect(canceled.isCanceled, isTrue);
    expect(canceled.cancellationReason, 'Landlord fixed it first');
    expect(controller.pendingTasks, isEmpty);
    expect(controller.canceledTasks.single.id, task.id);
    expect(controller.completedTasks, isEmpty);
    expect(notifications.cancelledTasks, contains(task.id));
  });
}
