import 'package:boring_tusk/src/app.dart';
import 'package:boring_tusk/src/services/app_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('creates a task from the quest log flow', (tester) async {
    final repository = MemoryTaskRepository();
    final notifications = FakeNotificationService();
    final controller = AppController(
      repository: repository,
      notificationService: notifications,
    );
    await controller.load();

    await tester.pumpWidget(BoringTuskApp(controller: controller));
    await tester.tap(find.byKey(const Key('add-task-button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('task-title-field')),
      'Wash the grim dishes',
    );
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-task-button')));
    await tester.pumpAndSettle();

    expect(find.text('Wash the grim dishes'), findsOneWidget);
    expect(controller.tasks, hasLength(1));
    expect(notifications.scheduledTasks, contains(controller.tasks.single.id));
  });
}
