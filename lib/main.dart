import 'package:flutter/material.dart';

import 'src/app.dart';
import 'src/services/app_controller.dart';
import 'src/services/notification_service.dart';
import 'src/services/task_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = SharedPreferencesTaskRepository();
  final notificationService = AppNotificationService();
  await notificationService.initialize();

  final controller = AppController(
    repository: repository,
    notificationService: notificationService,
  );
  await controller.load();

  runApp(BoringTuskApp(controller: controller));
}
