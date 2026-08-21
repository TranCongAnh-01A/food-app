import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_theme.dart';

// 1. Summon Shake Widget
class SummonShakeWidget extends StatelessWidget {
  final Widget child;
  final Animation<double> animation;

  const SummonShakeWidget({
    Key? key,
    required this.child,
    required this.animation,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        if (animation.value == 0) return child!;
        final sineValue = math.sin(animation.value * math.pi * 5);
        final shakeAmount = sineValue * 4.0;
        final rotateAmount = sineValue * 0.05;

        return Transform(
          transform: Matrix4.translationValues(
            shakeAmount,
            -shakeAmount * 0.5,
            0,
          )..rotateZ(rotateAmount),
          alignment: Alignment.center,
          child: child,
        );
      },
      child: child,
    );
  }
}

// 2. Burst Sparkles Widget
class BurstSparklesWidget extends StatefulWidget {
  final Animation<double> animation;
  const BurstSparklesWidget({Key? key, required this.animation})
    : super(key: key);

  @override
  State<BurstSparklesWidget> createState() => _BurstSparklesWidgetState();
}

class _BurstSparklesWidgetState extends State<BurstSparklesWidget> {
  late List<Map<String, dynamic>> _particles;

  @override
  void initState() {
    super.initState();
    final random = math.Random();
    _particles = List.generate(12, (index) {
      final angle = (index / 12) * math.pi * 2;
      final distance = 80 + random.nextDouble() * 40;
      return {
        'tx': math.cos(angle) * distance,
        'ty': math.sin(angle) * distance,
        'delay': random.nextDouble() * 0.2,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.animation,
      builder: (context, child) {
        if (widget.animation.value == 0) return const SizedBox.shrink();
        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: _particles.map((p) {
            double val =
                (widget.animation.value - p['delay']) / (1.0 - p['delay']);
            val = val.clamp(0.0, 1.0);

            final opacity = (val < 0.3)
                ? (val / 0.3)
                : (1 - ((val - 0.3) / 0.7));
            final scale = (val < 0.3)
                ? (val / 0.3 * 1.5)
                : (1.5 - ((val - 0.3) / 0.7 * 1.5));
            final dx =
                (p['tx'] as double) *
                (val < 0.3 ? (val / 0.3) : (1 + (val - 0.3)));
            final dy =
                (p['ty'] as double) *
                (val < 0.3 ? (val / 0.3) : (1 + (val - 0.3)));

            if (val == 0 || val == 1) return const SizedBox.shrink();

            return Transform.translate(
              offset: Offset(dx, dy),
              child: Transform.scale(
                scale: scale,
                child: Opacity(
                  opacity: opacity.clamp(0.0, 1.0),
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.accent,
                      boxShadow: [
                        BoxShadow(color: AppTheme.accent, blurRadius: 12),
                        BoxShadow(
                          color: const Color(0xFFFF7EB3).withOpacity(0.8),
                          blurRadius: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

// 3. Falling Petals Widget
class FallingPetalsWidget extends StatefulWidget {
  final AnimationController controller;
  const FallingPetalsWidget({Key? key, required this.controller})
    : super(key: key);

  @override
  State<FallingPetalsWidget> createState() => _FallingPetalsWidgetState();
}

class _FallingPetalsWidgetState extends State<FallingPetalsWidget> {
  late List<Map<String, dynamic>> _petals;

  @override
  void initState() {
    super.initState();
    final random = math.Random();
    _petals = List.generate(15, (index) {
      return {
        'startX': random.nextDouble(),
        'drift': (random.nextDouble() * 200 - 100),
        'delay': random.nextDouble() * 0.3,
        'isLight': random.nextBool(),
        'rotSpeed': random.nextDouble() * 2 + 1,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, child) {
        if (widget.controller.value == 0 || widget.controller.value == 1)
          return const SizedBox.shrink();

        return Stack(
          clipBehavior: Clip.none,
          children: _petals.map((p) {
            double val =
                (widget.controller.value - p['delay']) / (1.0 - p['delay']);
            val = val.clamp(0.0, 1.0);

            if (val == 0 || val == 1) return const SizedBox.shrink();

            final opacity = (val < 0.1)
                ? (val / 0.1)
                : (val > 0.8 ? (1 - (val - 0.8) / 0.2) : 1.0);

            return Align(
              alignment: Alignment(-1 + ((p['startX'] as double) * 2), -1.2),
              child: FractionalTranslation(
                translation: Offset(
                  (p['drift'] as double) / 100 * val,
                  val * 15,
                ),
                child: Transform.rotate(
                  angle: val * math.pi * 2 * (p['rotSpeed'] as double),
                  child: Opacity(
                    opacity: opacity.clamp(0.0, 1.0),
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: p['isLight']
                            ? AppTheme.accentLight
                            : const Color(0xFFFFCCE0),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(150),
                          bottomRight: Radius.circular(150),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF7EB3).withOpacity(0.3),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

// 4. Front Shine Reveal Widget
class FrontShineRevealWidget extends StatelessWidget {
  final Widget child;
  final Animation<double> animation;

  const FrontShineRevealWidget({
    Key? key,
    required this.child,
    required this.animation,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: AnimatedBuilder(
            animation: animation,
            builder: (context, _) {
              if (animation.value == 0 || animation.value == 1)
                return const SizedBox.shrink();

              final dx = -1.5 + (animation.value * 4.5);
              return ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Transform.translate(
                  offset: Offset(dx * 260, 0),
                  child: Transform.rotate(
                    angle: 25 * math.pi / 180,
                    child: Container(
                      width: 150,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            Colors.white.withOpacity(0.6),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// 5. Summon Glow Widget
class SummonGlowWidget extends StatelessWidget {
  final Animation<double> animation;
  const SummonGlowWidget({Key? key, required this.animation}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        if (animation.value == 0) return const SizedBox.shrink();
        return Opacity(
          opacity: animation.value,
          child: Container(
            width: 340,
            height: 470,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFFF7EB3).withOpacity(0.5),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.7],
              ),
            ),
          ),
        );
      },
    );
  }
}
