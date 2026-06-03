import 'package:flutter/material.dart';

import 'boar_mascot.dart';

class BoarBadge extends StatelessWidget {
  const BoarBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: const Color(0xFFFFD17A),
      child: const BoarMascot(size: 38),
    );
  }
}
