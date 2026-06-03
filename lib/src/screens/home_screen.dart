import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/app_controller.dart';
import '../widgets/boar_badge.dart';
import '../widgets/exp_card.dart';
import '../widgets/task_card.dart';
import 'create_task_screen.dart';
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
              _QuestLog(controller: widget.controller),
              ProgressScreen(controller: widget.controller),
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
                icon: Icon(Icons.military_tech_outlined),
                selectedIcon: Icon(Icons.military_tech),
                label: 'Progress',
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        ExpCard(profile: controller.profile),
        const SizedBox(height: 18),
        Text(
          'Quest Log',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Point the tusk at something boring. Future-you gets the EXP.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        if (pendingTasks.isEmpty)
          const _EmptyQuestLog()
        else
          ...pendingTasks.map(
            (task) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TaskCard(
                task: task,
                expectedExp: controller.expectedExp(task),
                isEligible: controller.isEligible(task),
                onTap: () => _openTask(context, task),
              ),
            ),
          ),
      ],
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.landscape,
              size: 54,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 12),
            Text(
              'No boring targets yet',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Set a future task and let the tiny boar of momentum get dramatic about it.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
