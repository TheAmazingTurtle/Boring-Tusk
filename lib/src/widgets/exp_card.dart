import 'package:flutter/material.dart';

import '../models/profile.dart';

class ExpCard extends StatelessWidget {
  const ExpCard({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF4A2E1E),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Level ${profile.level}',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const Spacer(),
                const Text('🐗', style: TextStyle(fontSize: 32)),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: profile.expIntoLevel / 100,
              minHeight: 12,
              borderRadius: BorderRadius.circular(999),
              backgroundColor: Colors.white24,
              color: const Color(0xFFFFC857),
            ),
            const SizedBox(height: 10),
            Text(
              '${profile.expIntoLevel}/100 EXP to next level • ${profile.totalExp} total',
              style: const TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
