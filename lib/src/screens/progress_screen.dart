import 'package:flutter/material.dart';

import '../models/achievement.dart';
import '../models/task.dart';
import '../services/achievement_service.dart';
import '../services/app_controller.dart';
import '../widgets/boar_mascot.dart';
import '../widgets/exp_card.dart';
import '../widgets/tusk_components.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final profile = controller.profile;
    final achievements = AchievementService().evaluate(
      tasks: controller.tasks,
      profile: profile,
    );
    final unlockedCount = achievements
        .where((achievement) => achievement.unlocked)
        .length;
    final weeklyCompleted = _countRecent(controller.completedTasks);
    final weeklyCanceled = _countRecent(controller.canceledTasks);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        TuskPanel(
          color: const Color(0xFFFFFBF2),
          child: Row(
            children: [
              const BoarMascot(size: 72, mood: BoarMood.happy),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bramble’s human',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$unlockedCount of ${achievements.length} milestones unlocked',
                      style: const TextStyle(color: Color(0xFF6F5B49)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ExpCard(profile: profile),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          childAspectRatio: 2.3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          children: [
            TuskStatPill(
              icon: Icons.bolt,
              label: 'Total EXP',
              value: profile.totalExp.toString(),
            ),
            TuskStatPill(
              icon: Icons.check_circle_outline,
              label: 'Completed',
              value: profile.completedTaskCount.toString(),
            ),
            TuskStatPill(
              icon: Icons.today_outlined,
              label: 'Daily streak',
              value: '${profile.dailyStreakCount}',
            ),
            TuskStatPill(
              icon: Icons.workspace_premium_outlined,
              label: 'Milestones',
              value: '$unlockedCount/${achievements.length}',
            ),
          ],
        ),
        const SizedBox(height: 18),
        TuskPanel(
          color: const Color(0xFFFFE8B0),
          borderColor: const Color(0xFFC88322),
          child: Text(
            'Gentle rule: missed timing only softens EXP. The boring thing still counts as a win when you do it.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: const Color(0xFF3B2618),
            ),
          ),
        ),
        const SizedBox(height: 22),
        TuskSectionHeader(
          title: 'This week',
          subtitle:
              '$weeklyCompleted completed • $weeklyCanceled canceled with context',
        ),
        const SizedBox(height: 10),
        TuskPanel(
          child: Text(
            weeklyCompleted == 0
                ? 'No charges landed this week yet. Start small; Bramble respects boring victories.'
                : 'You landed $weeklyCompleted boring ${weeklyCompleted == 1 ? 'thing' : 'things'} this week. That is real momentum.',
          ),
        ),
        const SizedBox(height: 22),
        TuskSectionHeader(
          title: 'Milestones',
          subtitle: 'Visible proof that follow-through is becoming familiar.',
        ),
        const SizedBox(height: 12),
        ...AchievementTrack.values.map(
          (track) => _AchievementTrackSection(
            track: track,
            achievements: achievements
                .where((achievement) => achievement.track == track)
                .toList(),
          ),
        ),
      ],
    );
  }

  int _countRecent(List<BoringTuskTask> tasks) {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return tasks.where((task) {
      final timestamp = task.completedAt ?? task.canceledAt;
      return timestamp != null && timestamp.isAfter(cutoff);
    }).length;
  }
}

class _AchievementTrackSection extends StatelessWidget {
  const _AchievementTrackSection({
    required this.track,
    required this.achievements,
  });

  final AchievementTrack track;
  final List<Achievement> achievements;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            track.label,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          ...achievements.map(
            (achievement) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TuskAchievementBadge(
                title: achievement.title,
                description: achievement.description,
                unlocked: achievement.unlocked,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
