import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/app_controller.dart';
import '../widgets/boar_badge.dart';
import '../widgets/boar_mascot.dart';
import '../widgets/exp_card.dart';
import '../widgets/task_card.dart';
import '../widgets/tusk_components.dart';
import 'archive_screen.dart';
import 'create_task_screen.dart';
import 'pet_screen.dart';
import 'progress_screen.dart';
import 'task_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('BoringTusk'),
            actions: const [
              Padding(padding: EdgeInsets.only(right: 16), child: BoarBadge()),
            ],
          ),
          body: IndexedStack(
            index: _currentIndex,
            children: [
              TickerMode(
                enabled: _currentIndex == 0,
                child: _QuestLog(controller: widget.controller),
              ),
              TickerMode(
                enabled: _currentIndex == 1,
                child: ArchiveScreen(controller: widget.controller),
              ),
              TickerMode(enabled: _currentIndex == 2, child: const PetScreen()),
              TickerMode(
                enabled: _currentIndex == 3,
                child: ProgressScreen(controller: widget.controller),
              ),
            ],
          ),
          floatingActionButton: _currentIndex == 0
              ? FloatingActionButton.extended(
                  key: const Key('add-task-button'),
                  onPressed: _openCreateTask,
                  icon: const Icon(Icons.add),
                  label: const Text('New charge'),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() => _currentIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.assignment_outlined),
                selectedIcon: Icon(Icons.assignment),
                label: 'Quests',
              ),
              NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2),
                label: 'Archive',
              ),
              NavigationDestination(
                icon: Icon(Icons.pets_outlined),
                selectedIcon: Icon(Icons.pets),
                label: 'Pet',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openCreateTask() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CreateTaskScreen(controller: widget.controller),
      ),
    );
  }
}

class _QuestLog extends StatelessWidget {
  const _QuestLog({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final pendingTasks = controller.pendingTasks;
    final now = DateTime.now();
    final overdue = pendingTasks
        .where((task) => task.scheduledAt.isBefore(now))
        .toList();
    final today = pendingTasks
        .where((task) => !task.scheduledAt.isBefore(now) && _isToday(task))
        .toList();
    final upcoming = pendingTasks
        .where((task) => !_isToday(task) && !task.scheduledAt.isBefore(now))
        .toList();
    final nextTask = pendingTasks.isEmpty ? null : pendingTasks.first;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        ExpCard(profile: controller.profile),
        const SizedBox(height: 18),
        TuskSectionHeader(
          title: 'Quest Log',
          subtitle:
              'One committed boring thing at a time. No shame, no noise.',
        ),
        const SizedBox(height: 14),
        if (nextTask != null) _NextCommitment(task: nextTask),
        if (nextTask != null) const SizedBox(height: 18),
        if (pendingTasks.isEmpty)
          const _EmptyQuestLog()
        else ...[
          _TaskSection(
            title: 'Overdue',
            subtitle: 'Still worth doing. EXP is softer, not gone.',
            tasks: overdue,
            controller: controller,
          ),
          _TaskSection(
            title: 'Today',
            subtitle: 'Future-you is close now.',
            tasks: today,
            controller: controller,
          ),
          _TaskSection(
            title: 'Upcoming',
            subtitle: 'Plans Bramble is keeping warm.',
            tasks: upcoming,
            controller: controller,
          ),
        ],
      ],
    );
  }

  bool _isToday(BoringTuskTask task) {
    final now = DateTime.now();
    return task.scheduledAt.year == now.year &&
        task.scheduledAt.month == now.month &&
        task.scheduledAt.day == now.day;
  }
}

class _NextCommitment extends StatelessWidget {
  const _NextCommitment({required this.task});

  final BoringTuskTask task;

  @override
  Widget build(BuildContext context) {
    return TuskPanel(
      color: const Color(0xFF4A2E1E),
      borderColor: const Color(0xFF4A2E1E),
      child: Row(
        children: [
          const BoarMascot(size: 56, mood: BoarMood.charging),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Next commitment',
                  style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  task.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskSection extends StatelessWidget {
  const _TaskSection({
    required this.title,
    required this.subtitle,
    required this.tasks,
    required this.controller,
  });

  final String title;
  final String subtitle;
  final List<BoringTuskTask> tasks;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TuskSectionHeader(title: title, subtitle: subtitle),
          const SizedBox(height: 10),
          ...tasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TaskCard(
                task: task,
                expectedExp: controller.expectedExp(task),
                isEligible: controller.isEligible(task),
                onTap: () => _openTask(context, task),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openTask(BuildContext context, BoringTuskTask task) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            TaskDetailScreen(controller: controller, taskId: task.id),
      ),
    );
  }
}

class _EmptyQuestLog extends StatelessWidget {
  const _EmptyQuestLog();

  @override
  Widget build(BuildContext context) {
    return TuskEmptyState(
      title: 'Nothing committed yet',
      body:
          'Pick one small boring task and schedule it for later. Bramble will remember, so your brain can stop juggling it.',
    );
  }
}
