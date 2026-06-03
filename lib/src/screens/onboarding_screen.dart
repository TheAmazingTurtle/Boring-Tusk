import 'package:flutter/material.dart';

import '../services/app_controller.dart';
import '../widgets/boar_mascot.dart';
import '../widgets/tusk_components.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 18),
            const Center(child: BoarMascot(size: 112, mood: BoarMood.happy)),
            const SizedBox(height: 18),
            Text(
              'Meet Bramble.',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              'BoringTusk is for tasks you avoid—not because you are lazy, but because starting is weirdly expensive. Once committed, only notes can change.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: const Color(0xFF6F5B49),
              ),
            ),
            const SizedBox(height: 22),
            const _OnboardingRule(
              title: 'Plan ahead',
              body:
                  'Schedule at least 2 hours into the future to earn EXP. Farther plans are worth more.',
            ),
            const SizedBox(height: 12),
            const _OnboardingRule(
              title: 'Commit once',
              body:
                  'Title, time, and difficulty lock in. You can still edit notes if context changes.',
            ),
            const SizedBox(height: 12),
            const _OnboardingRule(
              title: 'Cancel without shame',
              body:
                  'Life happens. Canceling asks for a reason so the archive stays honest, not punitive.',
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('finish-onboarding-button'),
              onPressed: controller.completeOnboarding,
              child: const Text('Start gently'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingRule extends StatelessWidget {
  const _OnboardingRule({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return TuskPanel(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BoarMascot(size: 44, mood: BoarMood.idle),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
