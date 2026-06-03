import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/profile.dart';
import '../models/task.dart';
import 'exp_service.dart';
import 'notification_service.dart';
import 'task_repository.dart';

class AppController extends ChangeNotifier {
  AppController({
    required TaskRepository repository,
    required AppNotificationService notificationService,
    ExpService? expService,
    Uuid? uuid,
  }) : _repository = repository,
       _notificationService = notificationService,
       _expService = expService ?? ExpService(),
       _uuid = uuid ?? const Uuid();

  final TaskRepository _repository;
  final AppNotificationService _notificationService;
  final ExpService _expService;
  final Uuid _uuid;

  List<BoringTuskTask> _tasks = [];
  Profile _profile = const Profile.empty();
  bool _isLoaded = false;

  List<BoringTuskTask> get tasks => List.unmodifiable(_tasks);

  Profile get profile => _profile;

  bool get isLoaded => _isLoaded;

  List<BoringTuskTask> get pendingTasks {
    final pending = _tasks
        .where((task) => task.status == TaskStatus.pending)
        .toList();
    pending.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return pending;
  }

  List<BoringTuskTask> get completedTasks {
    final completed = _tasks
        .where((task) => task.status == TaskStatus.completed)
        .toList();
    completed.sort((a, b) => b.completedAt!.compareTo(a.completedAt!));
    return completed;
  }

  Future<void> load() async {
    _tasks = await _repository.loadTasks();
    _profile = await _repository.loadProfile();
    _isLoaded = true;
    notifyListeners();
  }

  bool isEligible(BoringTuskTask task) => _expService.isEligible(task);

  int expectedExp(BoringTuskTask task, {DateTime? completedAt}) {
    return _expService.expectedExp(task, completedAt ?? task.scheduledAt);
  }

  Future<BoringTuskTask> addTask({
    required String title,
    required String notes,
    required DateTime scheduledAt,
    required TaskDifficulty difficulty,
  }) async {
    final now = DateTime.now();
    final task = BoringTuskTask(
      id: _uuid.v4(),
      title: title.trim(),
      notes: notes.trim(),
      scheduledAt: scheduledAt,
      createdAt: now,
      difficulty: difficulty,
      status: TaskStatus.pending,
      awardedExp: 0,
    );

    _tasks = [..._tasks, task];
    await _repository.saveTasks(_tasks);
    await _notificationService.scheduleTaskReminder(task);
    notifyListeners();
    return task;
  }

  Future<BoringTuskTask> completeTask(
    BoringTuskTask task, {
    DateTime? completedAt,
  }) async {
    if (task.isCompleted) {
      return task;
    }

    final finishedAt = completedAt ?? DateTime.now();
    final awardedExp = _expService.expectedExp(task, finishedAt);
    final completedTask = task.copyWith(
      status: TaskStatus.completed,
      completedAt: finishedAt,
      awardedExp: awardedExp,
    );

    _tasks = _tasks
        .map((candidate) => candidate.id == task.id ? completedTask : candidate)
        .toList();
    _profile = _expService.applyCompletion(_profile, awardedExp);

    await _repository.saveTasks(_tasks);
    await _repository.saveProfile(_profile);
    await _notificationService.cancelTaskReminder(task);
    notifyListeners();
    return completedTask;
  }
}
