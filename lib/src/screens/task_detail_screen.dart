import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../services/app_controller.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({
    super.key,
    required this.controller,
    required this.taskId,
  });

  final AppController controller;
  final String taskId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final task = controller.tasks.firstWhere((item) => item.id == taskId);
        final expNow = controller.expectedExp(
          task,
          completedAt: DateTime.now(),
        );

        return Scaffold(
          appBar: AppBar(title: const Text('Task detail')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      if (task.notes.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text(task.notes),
                      ],
                      const SizedBox(height: 18),
                      _DetailRow(
                        icon: Icons.schedule,
                        label: 'Scheduled',
                        value: DateFormat(
                          'EEE, MMM d • h:mm a',
                        ).format(task.scheduledAt),
                      ),
                      _DetailRow(
                        icon: Icons.fitness_center,
                        label: 'Difficulty',
                        value: task.difficulty.label,
                      ),
                      _DetailRow(
                        icon: Icons.bolt,
                        label: 'EXP if completed now',
                        value: '$expNow EXP',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (task.isCompleted)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.check_circle),
                    title: Text('Completed for ${task.awardedExp} EXP'),
                    subtitle: Text(
                      DateFormat(
                        'EEE, MMM d • h:mm a',
                      ).format(task.completedAt!),
                    ),
                  ),
                )
              else
                FilledButton.icon(
                  key: const Key('complete-task-button'),
                  onPressed: () => _complete(context, task),
                  icon: const Icon(Icons.done),
                  label: const Text('I did the boring thing'),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _complete(BuildContext context, BoringTuskTask task) async {
    final completedTask = await controller.completeTask(task);
    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          completedTask.awardedExp > 0
              ? 'Tusk impact! +${completedTask.awardedExp} EXP'
              : 'Completed. No EXP this time, but the wall has a dent.',
        ),
      ),
    );
    Navigator.of(context).pop();
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 10),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w700)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
