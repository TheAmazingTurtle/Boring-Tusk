import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';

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
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: isEligible
                    ? const Color(0xFFFFD17A)
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                child: Icon(isEligible ? Icons.bolt : Icons.timelapse),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat(
                        'EEE, MMM d • h:mm a',
                      ).format(task.scheduledAt),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isEligible
                          ? 'Worth up to $expectedExp EXP'
                          : 'No EXP: too soon',
                      style: TextStyle(
                        color: isEligible
                            ? Theme.of(context).colorScheme.secondary
                            : Theme.of(context).colorScheme.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
