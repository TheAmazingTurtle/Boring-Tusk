import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../services/app_controller.dart';
import '../widgets/tusk_components.dart';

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
        final expNow = controller.expectedExp(task, completedAt: DateTime.now());

        return Scaffold(
          appBar: AppBar(title: const Text('Task detail')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TuskPanel(
                color: _difficultySurface(task.difficulty),
                borderColor: _difficultyAccent(task.difficulty),
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    _InlineInfo(
                      key: const Key('task-detail-date'),
                      icon: Icons.schedule,
                      text: DateFormat(
                        'EEE, MMM d • h:mm a',
                      ).format(task.scheduledAt),
                    ),
                    const SizedBox(height: 12),
                    _NotesBlock(task: task, onEdit: () => _editNote(context, task)),
                    const SizedBox(height: 12),
                    _InlineInfo(
                      key: const Key('task-detail-exp'),
                      icon: Icons.bolt,
                      text: '$expNow EXP',
                      color: const Color(0xFF8A4F2A),
                    ),
                    const SizedBox(height: 16),
                    if (task.isCompleted)
                      _StatusPanel(
                        title: 'Completed for ${task.awardedExp} EXP',
                        subtitle: DateFormat(
                          'EEE, MMM d • h:mm a',
                        ).format(task.completedAt!),
                        tone: _StatusTone.success,
                      )
                    else if (task.isCanceled)
                      _StatusPanel(
                        title: 'Canceled with context',
                        subtitle: task.cancellationReason ?? '',
                        tone: _StatusTone.neutral,
                      )
                    else
                      _PendingActions(
                        onComplete: () => _complete(context, task),
                        onCancel: () => _cancel(context, task),
                      ),
                  ],
                ),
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
              : 'Completed. No EXP this time, but the boring thing is done.',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _cancel(BuildContext context, BoringTuskTask task) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => const _CancelTaskDialog(),
    );
    if (reason == null) {
      return;
    }

    try {
      await controller.cancelTask(task, reason: reason);
    } on ArgumentError catch (error) {
      if (!context.mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message?.toString() ?? 'Reason required.'),
        ),
      );
      return;
    }

    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task canceled and archived.')),
    );
    Navigator.of(context).pop();
  }

  Future<void> _editNote(BuildContext context, BoringTuskTask task) async {
    final notes = await showDialog<String>(
      context: context,
      builder: (context) => _EditNoteDialog(initialNotes: task.notes),
    );
    if (notes == null) {
      return;
    }

    await controller.updateTaskNotes(task: task, notes: notes);
  }
}

class _NotesBlock extends StatelessWidget {
  const _NotesBlock({required this.task, required this.onEdit});

  final BoringTuskTask task;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    if (task.notes.isEmpty) {
      return TextButton.icon(
        key: const Key('edit-note-button'),
        onPressed: onEdit,
        icon: const Icon(Icons.note_add_outlined),
        label: const Text('Add note'),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(key: const Key('task-detail-notes'), task.notes),
        TextButton.icon(
          key: const Key('edit-note-button'),
          onPressed: onEdit,
          icon: const Icon(Icons.edit_note),
          label: const Text('Edit note'),
        ),
      ],
    );
  }
}

class _EditNoteDialog extends StatefulWidget {
  const _EditNoteDialog({required this.initialNotes});

  final String initialNotes;

  @override
  State<_EditNoteDialog> createState() => _EditNoteDialogState();
}

class _EditNoteDialogState extends State<_EditNoteDialog> {
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.initialNotes);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Task note'),
      content: TextField(
        key: const Key('task-note-field'),
        controller: _notesController,
        decoration: const InputDecoration(labelText: 'Note'),
        maxLines: 4,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Back'),
        ),
        FilledButton(
          key: const Key('save-note-button'),
          onPressed: () => Navigator.of(context).pop(_notesController.text),
          child: const Text('Save note'),
        ),
      ],
    );
  }
}

class _InlineInfo extends StatelessWidget {
  const _InlineInfo({
    super.key,
    required this.icon,
    required this.text,
    this.color,
  });

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? const Color(0xFF6F5B49);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: effectiveColor),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              color: effectiveColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

class _CancelTaskDialog extends StatefulWidget {
  const _CancelTaskDialog();

  @override
  State<_CancelTaskDialog> createState() => _CancelTaskDialogState();
}

class _CancelTaskDialogState extends State<_CancelTaskDialog> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cancel task?'),
      content: TextField(
        key: const Key('cancel-reason-field'),
        controller: _reasonController,
        decoration: const InputDecoration(
          labelText: 'Reason required',
          helperText: 'No shame. Just record what changed.',
        ),
        maxLines: 3,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Back'),
        ),
        FilledButton(
          key: const Key('confirm-cancel-task-button'),
          onPressed: () {
            final reason = _reasonController.text.trim();
            if (reason.isEmpty) {
              return;
            }
            Navigator.of(context).pop(reason);
          },
          child: const Text('Cancel task'),
        ),
      ],
    );
  }
}

class _PendingActions extends StatelessWidget {
  const _PendingActions({required this.onComplete, required this.onCancel});

  final VoidCallback onComplete;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            key: const Key('cancel-task-button'),
            onPressed: onCancel,
            icon: const Icon(Icons.close),
            label: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: FilledButton.icon(
            key: const Key('complete-task-button'),
            onPressed: onComplete,
            icon: const Icon(Icons.done),
            label: const Text('Done'),
          ),
        ),
      ],
    );
  }
}

enum _StatusTone { success, neutral }

class _StatusPanel extends StatelessWidget {
  const _StatusPanel({
    required this.title,
    required this.subtitle,
    required this.tone,
  });

  final String title;
  final String subtitle;
  final _StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final color = tone == _StatusTone.success
        ? const Color(0xFFFFE8B0)
        : const Color(0xFFF1E8D8);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8D8BD)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(subtitle, maxLines: 3, overflow: TextOverflow.ellipsis),
          ],
        ],
      ),
    );
  }
}

Color _difficultySurface(TaskDifficulty difficulty) {
  switch (difficulty) {
    case TaskDifficulty.easy:
      return const Color(0xFFFFFBF2);
    case TaskDifficulty.medium:
      return const Color(0xFFFFF2D4);
    case TaskDifficulty.hard:
      return const Color(0xFFFFE8DC);
  }
}

Color _difficultyAccent(TaskDifficulty difficulty) {
  switch (difficulty) {
    case TaskDifficulty.easy:
      return const Color(0xFFE9DCC4);
    case TaskDifficulty.medium:
      return const Color(0xFFC88322);
    case TaskDifficulty.hard:
      return const Color(0xFFD05A35);
  }
}
