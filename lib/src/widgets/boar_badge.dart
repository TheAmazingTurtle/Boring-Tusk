import 'package:flutter/material.dart';

class BoarBadge extends StatelessWidget {
  const BoarBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: const Color(0xFFFFD17A),
      child: Text('🐗', style: Theme.of(context).textTheme.titleLarge),
    );
  }
}
