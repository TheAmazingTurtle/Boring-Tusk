import 'package:boring_tusk/src/models/profile.dart';
import 'package:boring_tusk/src/models/task.dart';
import 'package:boring_tusk/src/services/notification_service.dart';
import 'package:boring_tusk/src/services/task_repository.dart';

class MemoryTaskRepository implements TaskRepository {
  List<BoringTuskTask> storedTasks = [];
  Profile storedProfile = const Profile.empty();
  bool storedOnboardingComplete = true;

  @override
  Future<List<BoringTuskTask>> loadTasks() async => storedTasks;

  @override
  Future<Profile> loadProfile() async => storedProfile;

  @override
  Future<void> saveProfile(Profile profile) async {
    storedProfile = profile;
  }

  @override
  Future<void> saveTasks(List<BoringTuskTask> tasks) async {
    storedTasks = tasks;
  }

  @override
  Future<bool> loadOnboardingComplete() async => storedOnboardingComplete;

  @override
  Future<void> saveOnboardingComplete(bool complete) async {
    storedOnboardingComplete = complete;
  }
}

class FakeNotificationService extends AppNotificationService {
  final scheduledTasks = <String>[];
  final cancelledTasks = <String>[];

  @override
  Future<void> initialize() async {}

  @override
  Future<void> scheduleTaskReminder(BoringTuskTask task) async {
    scheduledTasks.add(task.id);
  }

  @override
  Future<void> cancelTaskReminder(BoringTuskTask task) async {
    cancelledTasks.add(task.id);
  }
}
