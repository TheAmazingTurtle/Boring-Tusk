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
    expect(completed.awardedExp, 25);
    expect(controller.profile.totalExp, 25);
    expect(controller.profile.completedTaskCount, 1);
    expect(notifications.cancelledTasks, contains(task.id));
  });
}
