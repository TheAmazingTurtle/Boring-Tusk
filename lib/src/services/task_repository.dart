import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/profile.dart';
import '../models/task.dart';

abstract class TaskRepository {
  Future<List<BoringTuskTask>> loadTasks();

  Future<void> saveTasks(List<BoringTuskTask> tasks);

  Future<Profile> loadProfile();

  Future<void> saveProfile(Profile profile);

  Future<bool> loadOnboardingComplete();

  Future<void> saveOnboardingComplete(bool complete);
}

class SharedPreferencesTaskRepository implements TaskRepository {
  static const _tasksKey = 'boring_tusk.tasks';
  static const _profileKey = 'boring_tusk.profile';
  static const _onboardingCompleteKey = 'boring_tusk.onboarding_complete';

  @override
  Future<List<BoringTuskTask>> loadTasks() async {
    final preferences = await SharedPreferences.getInstance();
    final rawTasks = preferences.getString(_tasksKey);
    if (rawTasks == null) {
      return [];
    }

    final decoded = jsonDecode(rawTasks) as List<dynamic>;
    return decoded
        .map((item) => BoringTuskTask.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveTasks(List<BoringTuskTask> tasks) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = jsonEncode(tasks.map((task) => task.toJson()).toList());
    await preferences.setString(_tasksKey, encoded);
  }

  @override
  Future<Profile> loadProfile() async {
    final preferences = await SharedPreferences.getInstance();
    final rawProfile = preferences.getString(_profileKey);
    if (rawProfile == null) {
      return const Profile.empty();
    }

    return Profile.fromJson(jsonDecode(rawProfile) as Map<String, dynamic>);
  }

  @override
  Future<void> saveProfile(Profile profile) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  @override
  Future<bool> loadOnboardingComplete() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_onboardingCompleteKey) ?? false;
  }

  @override
  Future<void> saveOnboardingComplete(bool complete) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_onboardingCompleteKey, complete);
  }
}
