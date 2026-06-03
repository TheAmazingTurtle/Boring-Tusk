import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import 'boar_mascot.dart';
import 'tusk_components.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.expectedExp,
    required this.isEligible,
    required this.onTap,
  });

  final BoringTuskTask task;
  final int expectedExp;
  final bool isEligible;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TuskPanel(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderColor: _difficultyAccent(task.difficulty).withValues(alpha: 0.65),
      color: _difficultySurface(task.difficulty),
      child: Row(
        children: [
          BoarMascot(
            size: 48,
            mood: isEligible ? BoarMood.happy : BoarMood.sleeping,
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
                    color: const Color(0xFF3B2618),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEE, MMM d • h:mm a').format(task.scheduledAt),
                  style: const TextStyle(color: Color(0xFF6F5B49)),
                ),
                const SizedBox(height: 6),
                Text(
                  isEligible ? '$expectedExp EXP waiting' : 'No EXP: too soon',
                  style: TextStyle(
                    color: isEligible
                        ? const Color(0xFF8A4F2A)
                        : Theme.of(context).colorScheme.error,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, color: Color(0xFF8C7A63)),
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
      return const Color(0xFFFFF3D6);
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
