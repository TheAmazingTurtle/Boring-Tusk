import 'package:flutter/material.dart';

import '../models/profile.dart';
import 'boar_mascot.dart';
import 'tusk_components.dart';

class ExpCard extends StatelessWidget {
  const ExpCard({super.key, required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    return TuskPanel(
      color: const Color(0xFF4A2E1E),
      borderColor: const Color(0xFF4A2E1E),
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
              const BoarMascot(size: 44, mood: BoarMood.happy),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: profile.expIntoLevel / 100,
              minHeight: 12,
              backgroundColor: Colors.white24,
              color: const Color(0xFFFFC857),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${profile.expIntoLevel}/100 EXP to next level • ${profile.totalExp} total',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
