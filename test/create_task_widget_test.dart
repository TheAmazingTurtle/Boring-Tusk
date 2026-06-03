import 'package:boring_tusk/src/app.dart';
import 'package:boring_tusk/src/models/task.dart';
import 'package:boring_tusk/src/services/app_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('onboarding appears first launch and can be dismissed', (
    tester,
  ) async {
    final repository = MemoryTaskRepository()
      ..storedOnboardingComplete = false;
    final notifications = FakeNotificationService();
    final controller = AppController(
      repository: repository,
      notificationService: notifications,
    );
    await controller.load();

    await tester.pumpWidget(BoringTuskApp(controller: controller));

    expect(find.text('Meet Bramble.'), findsOneWidget);
    expect(find.textContaining('only notes can change'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('finish-onboarding-button')));
    await tester.pumpAndSettle();

    expect(repository.storedOnboardingComplete, isTrue);
    expect(find.text('Quest Log'), findsOneWidget);
  });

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
    await tester.dragUntilVisible(
      find.byKey(const Key('save-task-button')),
      find.byType(ListView).last,
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-task-button')));
    await tester.pumpAndSettle();

    expect(find.text('Wash the grim dishes'), findsWidgets);
    expect(controller.tasks, hasLength(1));
    expect(notifications.scheduledTasks, contains(controller.tasks.single.id));
  });

  testWidgets('home groups pending tasks by overdue today and upcoming', (
    tester,
  ) async {
    final repository = MemoryTaskRepository();
    final notifications = FakeNotificationService();
    final controller = AppController(
      repository: repository,
      notificationService: notifications,
    );
    await controller.load();
    await controller.addTask(
      title: 'Reply to old form',
      notes: '',
      scheduledAt: DateTime.now().subtract(const Duration(hours: 1)),
      difficulty: TaskDifficulty.easy,
    );
    await controller.addTask(
      title: 'Wash mug',
      notes: '',
      scheduledAt: DateTime.now().add(const Duration(hours: 3)),
      difficulty: TaskDifficulty.easy,
    );
    await controller.addTask(
      title: 'Book appointment',
      notes: '',
      scheduledAt: DateTime.now().add(const Duration(days: 2)),
      difficulty: TaskDifficulty.medium,
    );

    await tester.pumpWidget(BoringTuskApp(controller: controller));

    expect(find.text('Overdue'), findsOneWidget);
    expect(find.text('Reply to old form'), findsWidgets);
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Wash mug'), findsOneWidget);
    expect(find.text('Book appointment'), findsOneWidget);
  });

  testWidgets('create task communicates no-edit commitment', (tester) async {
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

    expect(find.text('Make a tiny pact'), findsOneWidget);
    expect(find.textContaining('only notes can change'), findsOneWidget);
    await tester.drag(find.byType(ListView).last, const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(find.textContaining('Android reminder'), findsOneWidget);
  });

  testWidgets('task detail has no full edit and can edit note', (tester) async {
    final repository = MemoryTaskRepository();
    final notifications = FakeNotificationService();
    final controller = AppController(
      repository: repository,
      notificationService: notifications,
    );
    await controller.load();
    await controller.addTask(
      title: 'Dust shelf',
      notes: 'Original note',
      scheduledAt: DateTime.now().add(const Duration(hours: 3)),
      difficulty: TaskDifficulty.easy,
    );

    await tester.pumpWidget(BoringTuskApp(controller: controller));
    await tester.tap(find.text('Dust shelf').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('task-detail-date')), findsOneWidget);
    expect(find.byKey(const Key('task-detail-notes')), findsOneWidget);
    expect(find.byKey(const Key('task-detail-exp')), findsOneWidget);
    expect(find.text('Easy'), findsNothing);
    expect(
      tester.getTopLeft(find.byKey(const Key('task-detail-date'))).dy,
      lessThan(
        tester.getTopLeft(find.byKey(const Key('task-detail-notes'))).dy,
      ),
    );
    expect(find.byKey(const Key('edit-task-button')), findsNothing);
    await tester.tap(find.byKey(const Key('edit-note-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('task-note-field')),
      'Keep a cloth nearby',
    );
    await tester.tap(find.byKey(const Key('save-note-button')));
    await tester.pumpAndSettle();

    expect(find.text('Keep a cloth nearby'), findsOneWidget);
    expect(controller.tasks.single.title, 'Dust shelf');
    expect(controller.tasks.single.notes, 'Keep a cloth nearby');
  });

  testWidgets('cancel flow requires and records a reason', (tester) async {
    final repository = MemoryTaskRepository();
    final notifications = FakeNotificationService();
    final controller = AppController(
      repository: repository,
      notificationService: notifications,
    );
    await controller.load();
    await controller.addTask(
      title: 'Clean fridge',
      notes: '',
      scheduledAt: DateTime.now().add(const Duration(hours: 3)),
      difficulty: TaskDifficulty.medium,
    );

    await tester.pumpWidget(BoringTuskApp(controller: controller));
    await tester.tap(find.text('Clean fridge').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('cancel-task-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-cancel-task-button')));
    await tester.pumpAndSettle();

    expect(controller.canceledTasks, isEmpty);

    await tester.enterText(
      find.byKey(const Key('cancel-reason-field')),
      'Food already expired into another dimension',
    );
    await tester.tap(find.byKey(const Key('confirm-cancel-task-button')));
    await tester.pumpAndSettle();

    expect(
      controller.canceledTasks.single.cancellationReason,
      contains('Food'),
    );
  });

  testWidgets('archive tabs show completed and canceled history', (
    tester,
  ) async {
    final repository = MemoryTaskRepository();
    final notifications = FakeNotificationService();
    final controller = AppController(
      repository: repository,
      notificationService: notifications,
    );
    await controller.load();
    final completedTask = await controller.addTask(
      title: 'Fold laundry',
      notes: '',
      scheduledAt: DateTime.now().add(const Duration(hours: 3)),
      difficulty: TaskDifficulty.easy,
    );
    await controller.completeTask(
      completedTask,
      completedAt: completedTask.scheduledAt,
    );
    final canceledTask = await controller.addTask(
      title: 'Scrub sink',
      notes: '',
      scheduledAt: DateTime.now().add(const Duration(hours: 3)),
      difficulty: TaskDifficulty.easy,
    );
    await controller.cancelTask(canceledTask, reason: 'Pipe goblin issue');

    await tester.pumpWidget(BoringTuskApp(controller: controller));
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();

    expect(find.text('Fold laundry'), findsOneWidget);
    await tester.tap(find.text('Canceled'));
    await tester.pumpAndSettle();
    expect(find.text('Scrub sink'), findsOneWidget);
    expect(find.textContaining('Pipe goblin issue'), findsOneWidget);
  });

  testWidgets('profile screen removes momentum streak', (tester) async {
    final repository = MemoryTaskRepository();
    final notifications = FakeNotificationService();
    final controller = AppController(
      repository: repository,
      notificationService: notifications,
    );
    await controller.load();

    await tester.pumpWidget(BoringTuskApp(controller: controller));
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Momentum streak'), findsNothing);
    expect(find.text('Daily streak'), findsOneWidget);
    expect(find.text('Milestones'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('First Charge'), findsOneWidget);
  });

  testWidgets('pet tab renders forest and responds to tap', (tester) async {
    final repository = MemoryTaskRepository();
    final notifications = FakeNotificationService();
    final controller = AppController(
      repository: repository,
      notificationService: notifications,
    );
    await controller.load();

    await tester.pumpWidget(BoringTuskApp(controller: controller));
    await tester.tap(find.text('Pet'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byKey(const Key('pet-forest')), findsOneWidget);
    expect(find.byKey(const Key('pet-boar')), findsOneWidget);
    expect(find.byKey(const Key('pet-message')), findsNothing);

    await tester.tap(find.byKey(const Key('pet-boar')));
    await tester.pump();

    expect(find.byKey(const Key('pet-boar')), findsOneWidget);
  });
}
