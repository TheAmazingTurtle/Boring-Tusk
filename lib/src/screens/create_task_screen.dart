import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../services/app_controller.dart';
import '../services/exp_service.dart';
import '../widgets/boar_mascot.dart';
import '../widgets/tusk_components.dart';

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
    final previewTask = BoringTuskTask(
      id: 'preview',
      title: _titleController.text,
      notes: _notesController.text,
      scheduledAt: _scheduledAt,
      createdAt: DateTime.now(),
      difficulty: _difficulty,
      status: TaskStatus.pending,
      awardedExp: 0,
    );
    final expService = ExpService();
    final eligible = expService.isEligible(previewTask);
    final previewExp = expService.expectedExp(previewTask, _scheduledAt);

    return Scaffold(
      appBar: AppBar(title: const Text('New charge')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TuskPanel(
              color: const Color(0xFF4A2E1E),
              borderColor: const Color(0xFF4A2E1E),
              child: Row(
                children: [
                  const BoarMascot(size: 64, mood: BoarMood.charging),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Make a tiny pact',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Choose one boring thing future-you can actually do. Once committed, only notes can change.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            TextFormField(
              key: const Key('task-title-field'),
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Task title',
                helperText: 'Example: clear the sink, email the dentist',
              ),
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Give Bramble one clear target.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes optional',
                helperText: 'Add context, supplies, or a smaller first step.',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 18),
            _DateTimePickerTile(
              scheduledAt: _scheduledAt,
              onChanged: (value) => setState(() => _scheduledAt = value),
            ),
            const SizedBox(height: 18),
            TuskSectionHeader(
              title: 'Difficulty',
              subtitle: 'Use this as honesty, not judgment.',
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
              previewExp: previewExp,
              multiplier: expService.difficultyMultiplier(_difficulty),
            ),
            const SizedBox(height: 12),
            const _ReminderNote(),
            const SizedBox(height: 24),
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
    return TuskPanel(
      onTap: () => _pickDateTime(context),
      child: Row(
        children: [
          const BoarMascot(size: 46, mood: BoarMood.idle),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'When will future-you charge?',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(DateFormat('EEE, MMM d • h:mm a').format(scheduledAt)),
              ],
            ),
          ),
          const Icon(Icons.edit_calendar, color: Color(0xFF8C7A63)),
        ],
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
  const _EligibilityCard({
    required this.eligible,
    required this.previewExp,
    required this.multiplier,
  });

  final bool eligible;
  final int previewExp;
  final int multiplier;

  @override
  Widget build(BuildContext context) {
    return TuskPanel(
      color: eligible
          ? const Color(0xFFFFE8B0)
          : Theme.of(context).colorScheme.errorContainer,
      borderColor: eligible
          ? const Color(0xFFC88322)
          : Theme.of(context).colorScheme.error,
      child: Row(
        children: [
          BoarMascot(
            size: 46,
            mood: eligible ? BoarMood.happy : BoarMood.sleeping,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              eligible
                  ? '$previewExp EXP if done on time. Planning ahead sets the base; difficulty applies a ${multiplier}x multiplier.'
                  : 'Too soon for EXP. Schedule at least 2 hours ahead; you can still commit for 0 EXP.',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderNote extends StatelessWidget {
  const _ReminderNote();

  @override
  Widget build(BuildContext context) {
    return TuskPanel(
      color: const Color(0xFFFFFBF2),
      padding: const EdgeInsets.all(14),
      child: const Text(
        'BoringTusk schedules one Android reminder at the committed time. If notifications are off, Android may ask you to allow them.',
      ),
    );
  }
}
