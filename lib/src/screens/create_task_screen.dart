import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../services/exp_service.dart';
import '../services/app_controller.dart';

class CreateTaskScreen extends StatefulWidget {
  const CreateTaskScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  DateTime _scheduledAt = DateTime.now().add(
    const Duration(hours: 2, minutes: 5),
  );
  TaskDifficulty _difficulty = TaskDifficulty.medium;

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eligible =
        _scheduledAt.difference(DateTime.now()) >= ExpService.minimumLeadTime;

    return Scaffold(
      appBar: AppBar(title: const Text('New charge')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Aim the tusk',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            const Text('Pick one boring thing future-you can actually do.'),
            const SizedBox(height: 20),
            TextFormField(
              key: const Key('task-title-field'),
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Task title'),
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Give the boar a target.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notes optional'),
              maxLines: 3,
            ),
            const SizedBox(height: 18),
            _DateTimePickerTile(
              scheduledAt: _scheduledAt,
              onChanged: (value) => setState(() => _scheduledAt = value),
            ),
            const SizedBox(height: 18),
            Text(
              'Difficulty',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            SegmentedButton<TaskDifficulty>(
              key: const Key('difficulty-segmented-button'),
              segments: TaskDifficulty.values
                  .map(
                    (difficulty) => ButtonSegment(
                      value: difficulty,
                      label: Text(difficulty.label),
                    ),
                  )
                  .toList(),
              selected: {_difficulty},
              onSelectionChanged: (selected) {
                setState(() => _difficulty = selected.first);
              },
            ),
            const SizedBox(height: 18),
            _EligibilityCard(
              eligible: eligible,
              baseExp: ExpService().baseExp(_difficulty),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              key: const Key('save-task-button'),
              onPressed: _saveTask,
              icon: const Icon(Icons.flag),
              label: const Text('Commit this task'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveTask() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    await widget.controller.addTask(
      title: _titleController.text,
      notes: _notesController.text,
      scheduledAt: _scheduledAt,
      difficulty: _difficulty,
    );

    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }
}

class _DateTimePickerTile extends StatelessWidget {
  const _DateTimePickerTile({
    required this.scheduledAt,
    required this.onChanged,
  });

  final DateTime scheduledAt;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.schedule),
        title: const Text('Scheduled for'),
        subtitle: Text(DateFormat('EEE, MMM d • h:mm a').format(scheduledAt)),
        trailing: const Icon(Icons.edit_calendar),
        onTap: () => _pickDateTime(context),
      ),
    );
  }

  Future<void> _pickDateTime(BuildContext context) async {
    final pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: scheduledAt,
    );
    if (pickedDate == null || !context.mounted) {
      return;
    }

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(scheduledAt),
    );
    if (pickedTime == null) {
      return;
    }

    onChanged(
      DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      ),
    );
  }
}

class _EligibilityCard extends StatelessWidget {
  const _EligibilityCard({required this.eligible, required this.baseExp});

  final bool eligible;
  final int baseExp;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: eligible
          ? const Color(0xFFFFE8B0)
          : Theme.of(context).colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(eligible ? Icons.bolt : Icons.info_outline),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                eligible
                    ? 'EXP eligible: worth up to $baseExp EXP.'
                    : 'Too soon for EXP. Schedule at least 2 hours ahead.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
