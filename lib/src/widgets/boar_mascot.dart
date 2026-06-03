import 'dart:math' as math;

import 'package:flutter/material.dart';

enum BoarMood { idle, walking, eating, sleeping, charging, happy }

enum BoarView { front, side }

class BoarMascot extends StatelessWidget {
  const BoarMascot({
    super.key,
    this.mood = BoarMood.idle,
    this.view = BoarView.front,
    this.facingRight = true,
    this.size = 96,
    this.animationValue = 0,
  });

  final BoarMood mood;
  final BoarView view;
  final bool facingRight;
  final double size;
  final double animationValue;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: BoarMascotPainter(
          mood: mood,
          view: view,
          facingRight: facingRight,
          animationValue: animationValue,
        ),
      ),
    );
  }
}

class BoarMascotPainter extends CustomPainter {
  const BoarMascotPainter({
    required this.mood,
    required this.view,
    required this.facingRight,
    required this.animationValue,
  });

  final BoarMood mood;
  final BoarView view;
  final bool facingRight;
  final double animationValue;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100;
    canvas.save();
    canvas.scale(scale);

    if (view == BoarView.side) {
      _paintSide(canvas);
      canvas.restore();
      return;
    }

    _paintFront(canvas);
    canvas.restore();
  }

  void _paintFront(Canvas canvas) {
    final bob = math.sin(animationValue * math.pi * 2) * 2;
    final chargeLean = mood == BoarMood.charging ? 5.0 : 0.0;
    canvas.translate(chargeLean, bob);

    final shadowPaint = Paint()
      ..color = const Color(0x332C1A12)
      ..style = PaintingStyle.fill;
    canvas.drawOval(const Rect.fromLTWH(18, 78, 64, 10), shadowPaint);

    final bodyPaint = Paint()..color = const Color(0xFF8A4F2A);
    final darkPaint = Paint()..color = const Color(0xFF4A2E1E);
    final snoutPaint = Paint()..color = const Color(0xFFC88358);
    final tuskPaint = Paint()..color = const Color(0xFFFFF4DC);
    final blushPaint = Paint()..color = const Color(0x55FFC0A0);

    canvas.drawOval(const Rect.fromLTWH(18, 28, 64, 48), bodyPaint);
    canvas.drawCircle(const Offset(34, 28), 11, bodyPaint);
    canvas.drawCircle(const Offset(66, 28), 11, bodyPaint);
    canvas.drawCircle(const Offset(34, 29), 6, darkPaint);
    canvas.drawCircle(const Offset(66, 29), 6, darkPaint);

    final hairPath = Path()
      ..moveTo(43, 25)
      ..lineTo(49, 12)
      ..lineTo(54, 25)
      ..lineTo(60, 14)
      ..lineTo(61, 31)
      ..close();
    canvas.drawPath(hairPath, darkPaint);

    canvas.drawOval(const Rect.fromLTWH(29, 38, 42, 29), snoutPaint);
    canvas.drawCircle(const Offset(42, 51), 3, darkPaint);
    canvas.drawCircle(const Offset(58, 51), 3, darkPaint);

    final leftTusk = Path()
      ..moveTo(34, 59)
      ..quadraticBezierTo(23, 64, 25, 50)
      ..quadraticBezierTo(30, 59, 39, 57)
      ..close();
    final rightTusk = Path()
      ..moveTo(66, 59)
      ..quadraticBezierTo(77, 64, 75, 50)
      ..quadraticBezierTo(70, 59, 61, 57)
      ..close();
    canvas.drawPath(leftTusk, tuskPaint);
    canvas.drawPath(rightTusk, tuskPaint);

    final eyeY = mood == BoarMood.sleeping ? 42.0 : 40.0;
    if (mood == BoarMood.sleeping) {
      final eyeStroke = Paint()
        ..color = darkPaint.color
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(38, 42), const Offset(45, 42), eyeStroke);
      canvas.drawLine(const Offset(55, 42), const Offset(62, 42), eyeStroke);
      _drawSleepZ(canvas, darkPaint);
    } else {
      canvas.drawCircle(Offset(42, eyeY), 4, darkPaint);
      canvas.drawCircle(Offset(58, eyeY), 4, darkPaint);
      canvas.drawCircle(
        Offset(43, eyeY - 1),
        1.3,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(59, eyeY - 1),
        1.3,
        Paint()..color = Colors.white,
      );
    }

    canvas.drawCircle(const Offset(28, 55), 5, blushPaint);
    canvas.drawCircle(const Offset(72, 55), 5, blushPaint);

    if (mood == BoarMood.eating) {
      final berryPaint = Paint()..color = const Color(0xFF8B2F5F);
      canvas.drawCircle(const Offset(30, 75), 3, berryPaint);
      canvas.drawCircle(const Offset(38, 78), 3, berryPaint);
      canvas.drawCircle(const Offset(32, 82), 3, berryPaint);
    }

    if (mood == BoarMood.charging) {
      final streakPaint = Paint()
        ..color = const Color(0x66C88322)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(1, 42), const Offset(16, 42), streakPaint);
      canvas.drawLine(const Offset(4, 55), const Offset(18, 55), streakPaint);
      canvas.drawLine(const Offset(1, 68), const Offset(14, 68), streakPaint);
    }
  }

  void _paintSide(Canvas canvas) {
    if (!facingRight) {
      canvas.translate(100, 0);
      canvas.scale(-1, 1);
    }

    final bob = math.sin(animationValue * math.pi * 2) * 1.6;
    final chargeLean = mood == BoarMood.charging ? 5.0 : 0.0;
    final happyBounce = mood == BoarMood.happy
        ? -math.sin(animationValue * math.pi * 4).abs() * 5
        : 0.0;
    canvas.translate(chargeLean, bob + happyBounce);

    final shadowPaint = Paint()
      ..color = const Color(0x332C1A12)
      ..style = PaintingStyle.fill;
    canvas.drawOval(const Rect.fromLTWH(15, 78, 72, 9), shadowPaint);

    final bodyPaint = Paint()..color = const Color(0xFF8A4F2A);
    final darkPaint = Paint()..color = const Color(0xFF4A2E1E);
    final snoutPaint = Paint()..color = const Color(0xFFC88358);
    final tuskPaint = Paint()..color = const Color(0xFFFFF4DC);
    final legPaint = Paint()..color = const Color(0xFF5F341F);

    canvas.drawOval(const Rect.fromLTWH(20, 35, 57, 36), bodyPaint);
    canvas.drawOval(const Rect.fromLTWH(61, 34, 27, 28), bodyPaint);
    canvas.drawOval(const Rect.fromLTWH(76, 43, 19, 14), snoutPaint);
    canvas.drawCircle(const Offset(88, 49), 2.3, darkPaint);

    final earPath = Path()
      ..moveTo(66, 35)
      ..lineTo(72, 22)
      ..lineTo(78, 37)
      ..close();
    canvas.drawPath(earPath, bodyPaint);
    canvas.drawPath(
      Path()
        ..moveTo(68, 35)
        ..lineTo(72, 27)
        ..lineTo(75, 36)
        ..close(),
      darkPaint,
    );

    final bristles = Path()
      ..moveTo(30, 36)
      ..lineTo(34, 25)
      ..lineTo(39, 36)
      ..lineTo(45, 24)
      ..lineTo(50, 37)
      ..lineTo(56, 27)
      ..lineTo(59, 39);
    canvas.drawPath(
      bristles,
      Paint()
        ..color = darkPaint.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final tuskPath = Path()
      ..moveTo(83, 55)
      ..quadraticBezierTo(95, 61, 94, 47)
      ..quadraticBezierTo(90, 55, 81, 53)
      ..close();
    canvas.drawPath(tuskPath, tuskPaint);

    if (mood == BoarMood.sleeping) {
      final eyeStroke = Paint()
        ..color = darkPaint.color
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(73, 43), const Offset(79, 43), eyeStroke);
      _drawSleepZ(canvas, darkPaint);
    } else {
      canvas.drawCircle(const Offset(76, 43), 3.3, darkPaint);
      canvas.drawCircle(
        const Offset(77, 42),
        1.1,
        Paint()..color = Colors.white,
      );
    }

    final legOffset = mood == BoarMood.walking
        ? math.sin(animationValue * math.pi * 8) * 2
        : 0.0;
    for (final leg in [
      (31.0, legOffset),
      (45.0, -legOffset),
      (62.0, -legOffset),
      (72.0, legOffset),
    ]) {
      final rect = Rect.fromLTWH(leg.$1, 64 + leg.$2, 6, 16);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        legPaint,
      );
    }

    final tailStroke = Paint()
      ..color = darkPaint.color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      const Rect.fromLTWH(10, 43, 16, 13),
      math.pi,
      math.pi,
      false,
      tailStroke,
    );

    if (mood == BoarMood.eating) {
      final berryPaint = Paint()..color = const Color(0xFF8B2F5F);
      canvas.drawCircle(const Offset(91, 64), 3, berryPaint);
      canvas.drawCircle(const Offset(84, 68), 2.5, berryPaint);
    }

    if (mood == BoarMood.charging) {
      final streakPaint = Paint()
        ..color = const Color(0x66C88322)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(0, 43), const Offset(16, 43), streakPaint);
      canvas.drawLine(const Offset(2, 56), const Offset(18, 56), streakPaint);
      canvas.drawLine(const Offset(6, 68), const Offset(20, 68), streakPaint);
    }
  }

  void _drawSleepZ(Canvas canvas, Paint paint) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'Z',
        style: TextStyle(
          color: paint.color,
          fontSize: 15,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, const Offset(73, 18));
  }

  @override
  bool shouldRepaint(covariant BoarMascotPainter oldDelegate) {
    return oldDelegate.mood != mood ||
        oldDelegate.view != view ||
        oldDelegate.facingRight != facingRight ||
        oldDelegate.animationValue != animationValue;
  }
}
