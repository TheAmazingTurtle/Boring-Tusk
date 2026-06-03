import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'services/app_controller.dart';
import 'theme.dart';

class BoringTuskApp extends StatelessWidget {
  const BoringTuskApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BoringTusk',
      debugShowCheckedModeBanner: false,
      theme: buildBoringTuskTheme(),
      home: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          if (!controller.onboardingComplete) {
            return OnboardingScreen(controller: controller);
          }

          return HomeScreen(controller: controller);
        },
      ),
    );
  }
}
