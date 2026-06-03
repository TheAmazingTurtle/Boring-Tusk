import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../services/app_controller.dart';
import '../widgets/boar_mascot.dart';
import '../widgets/tusk_components.dart';
import 'task_detail_screen.dart';

class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TuskSectionHeader(
              title: 'Archive',
              subtitle: 'Completed wins and honest cancellations live here.',
            ),
          ),
          const TabBar(
            tabs: [
              Tab(text: 'Completed'),
              Tab(text: 'Canceled'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _ArchiveList(
                  emptyTitle: 'No completed charges yet',
                  emptyBody:
                      'When a boring thing gets done, it becomes proof you can point the tusk and follow through.',
                  tasks: controller.completedTasks,
                  controller: controller,
                ),
                _ArchiveList(
                  emptyTitle: 'No cancellations yet',
                  emptyBody:
                      'Canceled tasks are not failures. They are context you chose to record instead of pretending.',
                  tasks: controller.canceledTasks,
                  controller: controller,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArchiveList extends StatelessWidget {
  const _ArchiveList({
    required this.emptyTitle,
    required this.emptyBody,
    required this.tasks,
    required this.controller,
  });

  final String emptyTitle;
  final String emptyBody;
  final List<BoringTuskTask> tasks;
  final AppController controller;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: TuskEmptyState(title: emptyTitle, body: emptyBody),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _ArchiveCard(
            task: task,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => TaskDetailScreen(
                    controller: controller,
                    taskId: task.id,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _ArchiveCard extends StatelessWidget {
  const _ArchiveCard({required this.task, required this.onTap});

  final BoringTuskTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final completed = task.isCompleted;
    return TuskPanel(
      onTap: onTap,
      color: completed ? const Color(0xFFFFFBF2) : const Color(0xFFF1E8D8),
      child: Row(
        children: [
          BoarMascot(
            size: 48,
            mood: completed ? BoarMood.happy : BoarMood.sleeping,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  completed ? _completedSubtitle(task) : _canceledSubtitle(task),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF6F5B49)),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF8C7A63)),
        ],
      ),
    );
  }

  String _completedSubtitle(BoringTuskTask task) {
    final formatter = DateFormat('EEE, MMM d • h:mm a');
    return '${task.awardedExp} EXP • ${formatter.format(task.completedAt!)}';
  }

  String _canceledSubtitle(BoringTuskTask task) {
    final formatter = DateFormat('EEE, MMM d • h:mm a');
    return '${formatter.format(task.canceledAt!)} • ${task.cancellationReason}';
  }
}
