import 'package:flutter/material.dart';

import '../services/app_controller.dart';
import '../widgets/exp_card.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final profile = controller.profile;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        ExpCard(profile: profile),
        const SizedBox(height: 18),
        Text(
          'Boar Stats',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 12),
        _StatTile(
          icon: Icons.bolt,
          label: 'Total EXP',
          value: profile.totalExp.toString(),
        ),
        _StatTile(
          icon: Icons.check_circle_outline,
          label: 'Completed tasks',
          value: profile.completedTaskCount.toString(),
        ),
        _StatTile(
          icon: Icons.local_fire_department_outlined,
          label: 'Momentum streak',
          value: '${profile.streakCount}',
        ),
        const SizedBox(height: 18),
        Card(
          color: const Color(0xFFFFE8B0),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Text(
              'Gentle rule: missed timing only softens EXP. The boring thing still counts as a win when you do it.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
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
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          leading: Icon(icon),
          title: Text(label),
          trailing: Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
      ),
    );
  }
}
