import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/boar_mascot.dart';

enum ForestObjectType { bush, tree, boulder }

enum ForestObjectState { idle, consumed, breaking, gone }

enum BrambleAction {
  wandering,
  walkingToBerry,
  eating,
  liningUpCharge,
  charging,
  sleeping,
  lookingAround,
}

enum ForestParticleType { berry, leaf, wood, rock, puff }

class PetScreen extends StatefulWidget {
  const PetScreen({super.key});

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen>
    with SingleTickerProviderStateMixin {
  static const _sceneWidth = 360.0;
  static const _sceneHeight = 560.0;
  static const _boarSize = 92.0;

  late final AnimationController _ticker;
  final _random = math.Random(7);
  final _objects = <ForestObject>[];
  final _particles = <ForestParticle>[];

  Offset _bramble = const Offset(180, 300);
  Offset _wanderTarget = const Offset(260, 250);
  ForestObject? _targetObject;
  BrambleAction _action = BrambleAction.wandering;
  double _actionTimer = 0;
  double _facing = 1;
  double _lastTick = 0;
  bool _tapHappy = false;

  @override
  void initState() {
    super.initState();
    _spawnInitialForest();
    _ticker =
        AnimationController(vsync: this, duration: const Duration(seconds: 12))
          ..addListener(_tick)
          ..repeat();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: SizedBox.expand(
              key: const Key('pet-forest'),
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _sceneWidth,
                  height: _sceneHeight,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: ForestPainter(
                            objects: _objects,
                            particles: _particles,
                            brambleY: _bramble.dy,
                          ),
                        ),
                      ),
                      Positioned(
                        left: (_bramble.dx - _boarSize / 2).clamp(
                          0,
                          _sceneWidth - _boarSize,
                        ),
                        top: (_bramble.dy - _boarSize * 0.72).clamp(
                          0,
                          _sceneHeight - _boarSize,
                        ),
                        child: GestureDetector(
                          key: const Key('pet-boar'),
                          onTap: _petBramble,
                          child: BoarMascot(
                            size: _boarSize,
                            view: BoarView.side,
                            facingRight: _facing >= 0,
                            mood: _boarMood,
                            animationValue: _ticker.value,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  BoarMood get _boarMood {
    if (_tapHappy) {
      return BoarMood.happy;
    }
    switch (_action) {
      case BrambleAction.walkingToBerry:
      case BrambleAction.wandering:
        return BoarMood.walking;
      case BrambleAction.eating:
        return BoarMood.eating;
      case BrambleAction.charging:
      case BrambleAction.liningUpCharge:
        return BoarMood.charging;
      case BrambleAction.sleeping:
        return BoarMood.sleeping;
      case BrambleAction.lookingAround:
        return BoarMood.idle;
    }
  }

  void _tick() {
    final current = _ticker.value * _ticker.duration!.inMilliseconds / 1000;
    var dt = current - _lastTick;
    if (dt < 0) {
      dt += _ticker.duration!.inMilliseconds / 1000;
    }
    _lastTick = current;
    dt = dt.clamp(0.0, 0.05);

    setState(() {
      _updateObjects(dt);
      _updateParticles(dt);
      _updateBramble(dt);
      _ensureForestPopulation();
    });
  }

  void _updateBramble(double dt) {
    if (_tapHappy) {
      _actionTimer -= dt;
      if (_actionTimer <= 0) {
        _tapHappy = false;
        _action = BrambleAction.wandering;
      }
      return;
    }

    switch (_action) {
      case BrambleAction.wandering:
        _maybeChooseTarget();
        _moveToward(_wanderTarget, speed: 36, dt: dt);
        if ((_bramble - _wanderTarget).distance < 10) {
          _action = _random.nextDouble() < 0.18
              ? BrambleAction.lookingAround
              : BrambleAction.wandering;
          _actionTimer = 0.8 + _random.nextDouble() * 0.8;
          _wanderTarget = _randomForestPoint();
        }
      case BrambleAction.walkingToBerry:
        final target = _targetObject;
        if (target == null || !target.isActive || !target.hasBerries) {
          _returnToWander();
          return;
        }
        _moveToward(target.position, speed: 46, dt: dt);
        if ((_bramble - target.position).distance < 23) {
          target.hasBerries = false;
          target.state = ForestObjectState.consumed;
          target.respawnTimer = 2.2;
          _emitParticles(target.position, ForestParticleType.berry, 9);
          _action = BrambleAction.eating;
          _actionTimer = 1.0;
        }
      case BrambleAction.liningUpCharge:
        final target = _targetObject;
        if (target == null || !target.isActive) {
          _returnToWander();
          return;
        }
        final lineUp = Offset(
          (target.position.dx - 72).clamp(28, _sceneWidth - 28),
          target.position.dy + 6,
        );
        _moveToward(lineUp, speed: 58, dt: dt);
        _facing = 1;
        if ((_bramble - lineUp).distance < 13) {
          _action = BrambleAction.charging;
        }
      case BrambleAction.charging:
        final target = _targetObject;
        if (target == null || !target.isActive) {
          _returnToWander();
          return;
        }
        _moveToward(target.position, speed: 150, dt: dt);
        if ((_bramble - target.position).distance < 26) {
          target.state = ForestObjectState.breaking;
          target.respawnTimer = 1.0;
          _emitParticles(
            target.position,
            target.type == ForestObjectType.tree
                ? ForestParticleType.wood
                : ForestParticleType.rock,
            14,
          );
          if (target.type == ForestObjectType.tree) {
            _emitParticles(
              target.position.translate(0, -24),
              ForestParticleType.leaf,
              10,
            );
          }
          _action = BrambleAction.lookingAround;
          _actionTimer = 0.55;
        }
      case BrambleAction.eating:
      case BrambleAction.sleeping:
      case BrambleAction.lookingAround:
        _actionTimer -= dt;
        if (_actionTimer <= 0) {
          _returnToWander();
        }
    }
  }

  void _maybeChooseTarget() {
    if (_random.nextDouble() > 0.012) {
      return;
    }

    final berryBushes = _objects
        .where((object) => object.isActive && object.hasBerries)
        .toList();
    if (berryBushes.isNotEmpty && _random.nextDouble() < 0.58) {
      _targetObject = _nearest(berryBushes);
      _action = BrambleAction.walkingToBerry;
      return;
    }

    final chargeTargets = _objects
        .where(
          (object) =>
              object.isActive &&
              (object.type == ForestObjectType.tree ||
                  object.type == ForestObjectType.boulder),
        )
        .toList();
    if (chargeTargets.isNotEmpty && _random.nextDouble() < 0.42) {
      _targetObject = chargeTargets[_random.nextInt(chargeTargets.length)];
      _action = BrambleAction.liningUpCharge;
      return;
    }

    if (_random.nextDouble() < 0.08) {
      _action = BrambleAction.sleeping;
      _actionTimer = 1.6;
    }
  }

  ForestObject _nearest(List<ForestObject> candidates) {
    candidates.sort(
      (a, b) => (_bramble - a.position).distance.compareTo(
        (_bramble - b.position).distance,
      ),
    );
    return candidates.first;
  }

  void _moveToward(Offset target, {required double speed, required double dt}) {
    final delta = target - _bramble;
    if (delta.distance <= 0.1) {
      return;
    }
    _facing = delta.dx >= 0 ? 1 : -1;
    final step = math.min(speed * dt, delta.distance);
    _bramble = _clampToForest(_bramble + delta / delta.distance * step);
  }

  void _returnToWander() {
    _targetObject = null;
    _wanderTarget = _randomForestPoint();
    _action = BrambleAction.wandering;
  }

  Offset _clampToForest(Offset value) {
    return Offset(
      value.dx.clamp(35, _sceneWidth - 35),
      value.dy.clamp(135, _sceneHeight - 35),
    );
  }

  void _updateObjects(double dt) {
    for (final object in _objects) {
      object.pop = math.min(1, object.pop + dt * 3);
      if (object.state == ForestObjectState.consumed ||
          object.state == ForestObjectState.breaking) {
        object.respawnTimer -= dt;
        if (object.respawnTimer <= 0) {
          object.state = ForestObjectState.gone;
        }
      }
    }
    _objects.removeWhere((object) => object.state == ForestObjectState.gone);
  }

  void _updateParticles(double dt) {
    for (final particle in _particles) {
      particle.age += dt;
      particle.position += particle.velocity * dt;
      particle.velocity += const Offset(0, 42) * dt;
    }
    _particles.removeWhere((particle) => particle.age >= particle.lifetime);
  }

  void _ensureForestPopulation() {
    final hasBerryBush = _objects.any(
      (object) => object.isActive && object.hasBerries,
    );
    if (!hasBerryBush) {
      _objects.add(_newObject(preferredType: ForestObjectType.bush));
    }
    while (_objects.length < 6) {
      _objects.add(_newObject());
    }
  }

  void _spawnInitialForest() {
    _objects
      ..add(_newObject(preferredType: ForestObjectType.bush))
      ..add(_newObject(preferredType: ForestObjectType.tree))
      ..add(_newObject(preferredType: ForestObjectType.boulder));
    while (_objects.length < 6) {
      _objects.add(_newObject());
    }
  }

  ForestObject _newObject({ForestObjectType? preferredType}) {
    final type = preferredType ?? ForestObjectType.values[_random.nextInt(3)];
    Offset position;
    var attempts = 0;
    do {
      position = _randomForestPoint();
      attempts++;
    } while (_objects.any(
          (object) => (object.position - position).distance < 54,
        ) &&
        attempts < 30);

    return ForestObject(
      id: DateTime.now().microsecondsSinceEpoch + _random.nextInt(9999),
      type: type,
      position: position,
      hasBerries: type == ForestObjectType.bush && _random.nextDouble() < 0.82,
    );
  }

  Offset _randomForestPoint() {
    return Offset(
      34 + _random.nextDouble() * (_sceneWidth - 68),
      145 + _random.nextDouble() * (_sceneHeight - 190),
    );
  }

  void _emitParticles(Offset origin, ForestParticleType type, int count) {
    for (var index = 0; index < count; index++) {
      final angle = _random.nextDouble() * math.pi * 2;
      final speed = 28 + _random.nextDouble() * 74;
      _particles.add(
        ForestParticle(
          type: type,
          position: origin,
          velocity: Offset(math.cos(angle), math.sin(angle)) * speed,
          lifetime: 0.45 + _random.nextDouble() * 0.45,
        ),
      );
    }
  }

  void _petBramble() {
    setState(() {
      _tapHappy = true;
      _actionTimer = 0.75;
    });
  }
}

class ForestObject {
  ForestObject({
    required this.id,
    required this.type,
    required this.position,
    required this.hasBerries,
    this.state = ForestObjectState.idle,
  });

  final int id;
  final ForestObjectType type;
  final Offset position;
  bool hasBerries;
  ForestObjectState state;
  double respawnTimer = 0;
  double pop = 0;

  bool get isActive => state == ForestObjectState.idle;
}

class ForestParticle {
  ForestParticle({
    required this.type,
    required this.position,
    required this.velocity,
    required this.lifetime,
  });

  final ForestParticleType type;
  Offset position;
  Offset velocity;
  final double lifetime;
  double age = 0;
}

class ForestPainter extends CustomPainter {
  ForestPainter({
    required this.objects,
    required this.particles,
    required this.brambleY,
  });

  final List<ForestObject> objects;
  final List<ForestParticle> particles;
  final double brambleY;

  @override
  void paint(Canvas canvas, Size size) {
    _drawBackground(canvas, size);

    final sortedObjects = [...objects]
      ..sort((a, b) => a.position.dy.compareTo(b.position.dy));
    for (final object in sortedObjects.where(
      (object) => object.position.dy <= brambleY,
    )) {
      _drawObject(canvas, object);
    }
    for (final object in sortedObjects.where(
      (object) => object.position.dy > brambleY,
    )) {
      _drawObject(canvas, object);
    }

    for (final particle in particles) {
      _drawParticle(canvas, particle);
    }
  }

  void _drawBackground(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFF4DC),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, 92, size.width, size.height - 92),
      Paint()..color = const Color(0xFFC7D889),
    );

    final hillPaint = Paint()..color = const Color(0xFFB0C66D);
    canvas.drawOval(Rect.fromLTWH(-70, 78, 260, 110), hillPaint);
    canvas.drawOval(Rect.fromLTWH(140, 72, 290, 120), hillPaint);

    final pathPaint = Paint()..color = const Color(0xFFE2C58A);
    final path = Path()
      ..moveTo(150, size.height)
      ..cubicTo(105, 430, 260, 350, 188, 250)
      ..cubicTo(150, 195, 175, 135, 222, 94)
      ..lineTo(270, 94)
      ..cubicTo(205, 160, 242, 224, 280, 285)
      ..cubicTo(345, 390, 220, 455, 238, size.height)
      ..close();
    canvas.drawPath(path, pathPaint);
  }

  void _drawObject(Canvas canvas, ForestObject object) {
    final scale = Curves.elasticOut.transform(object.pop.clamp(0, 1));
    canvas.save();
    canvas.translate(object.position.dx, object.position.dy);
    canvas.scale(scale);

    switch (object.type) {
      case ForestObjectType.bush:
        _drawBush(canvas, object);
      case ForestObjectType.tree:
        _drawTree(canvas);
      case ForestObjectType.boulder:
        _drawBoulder(canvas);
    }

    canvas.restore();
  }

  void _drawBush(Canvas canvas, ForestObject object) {
    final bushPaint = Paint()..color = const Color(0xFF5F8F3B);
    final darkBushPaint = Paint()..color = const Color(0xFF42692B);
    canvas.drawOval(const Rect.fromLTWH(-24, -18, 48, 31), darkBushPaint);
    canvas.drawCircle(const Offset(-14, -10), 15, bushPaint);
    canvas.drawCircle(const Offset(1, -17), 18, bushPaint);
    canvas.drawCircle(const Offset(16, -8), 14, bushPaint);
    if (object.hasBerries) {
      final berryPaint = Paint()..color = const Color(0xFF8B2F5F);
      for (final berry in const [
        Offset(-10, -15),
        Offset(6, -21),
        Offset(16, -9),
        Offset(-1, -7),
      ]) {
        canvas.drawCircle(berry, 3.4, berryPaint);
      }
    }
  }

  void _drawTree(Canvas canvas) {
    final trunkPaint = Paint()..color = const Color(0xFF79502F);
    final leafPaint = Paint()..color = const Color(0xFF4F8B3A);
    final darkLeafPaint = Paint()..color = const Color(0xFF37682B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-8, -30, 16, 44),
        const Radius.circular(5),
      ),
      trunkPaint,
    );
    canvas.drawCircle(const Offset(-18, -42), 21, darkLeafPaint);
    canvas.drawCircle(const Offset(5, -55), 27, leafPaint);
    canvas.drawCircle(const Offset(24, -38), 20, darkLeafPaint);
  }

  void _drawBoulder(Canvas canvas) {
    final boulderPaint = Paint()..color = const Color(0xFF8C8A7E);
    final darkPaint = Paint()
      ..color = const Color(0xFF6B695F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final path = Path()
      ..moveTo(-24, 5)
      ..quadraticBezierTo(-22, -18, -4, -24)
      ..quadraticBezierTo(20, -28, 28, -4)
      ..quadraticBezierTo(20, 18, -8, 18)
      ..quadraticBezierTo(-22, 17, -24, 5)
      ..close();
    canvas.drawPath(path, boulderPaint);
    canvas.drawPath(path, darkPaint);
    canvas.drawLine(const Offset(-8, -18), const Offset(-1, 13), darkPaint);
  }

  void _drawParticle(Canvas canvas, ForestParticle particle) {
    final progress = particle.age / particle.lifetime;
    final alpha = ((1 - progress) * 255).round().clamp(0, 255);
    final color = switch (particle.type) {
      ForestParticleType.berry => const Color(0xFF8B2F5F),
      ForestParticleType.leaf => const Color(0xFF4F8B3A),
      ForestParticleType.wood => const Color(0xFF79502F),
      ForestParticleType.rock => const Color(0xFF77756B),
      ForestParticleType.puff => const Color(0xFFFFE8B0),
    };
    canvas.drawCircle(
      particle.position,
      2.5 + (1 - progress) * 2,
      Paint()..color = color.withAlpha(alpha),
    );
  }

  @override
  bool shouldRepaint(covariant ForestPainter oldDelegate) => true;
}
