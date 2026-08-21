import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_theme.dart';

class AppBackground extends StatefulWidget {
  final Widget child;
  final bool isActive; 

  const AppBackground({super.key, required this.child, this.isActive = true});

  @override
  State<AppBackground> createState() => _AppBackgroundState();
}

class _AppBackgroundState extends State<AppBackground> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18), // zenDrift duration
    );
    if (widget.isActive) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant AppBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.bg,
            AppTheme.surfaceSoft,
          ],
        ),
      ),
      child: Stack(
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: _DriftPainter(animationValue: _controller.value),
                  size: Size.infinite,
                );
              },
            ),
          ),
          // Lớp phủ vân bề mặt chất liệu giấy/gốm (Grain & depth overlay)
          IgnorePointer(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.5,
                  colors: [
                    Colors.transparent,
                    AppTheme.oak.withValues(alpha: 0.03),
                  ],
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _DriftPainter extends CustomPainter {
  final double animationValue;

  final Paint _paint1 = Paint()
    ..color = AppTheme.terracottaSoft.withValues(alpha: 0.32)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50);

  final Paint _paint2 = Paint()
    ..color = AppTheme.matchaSoft.withValues(alpha: 0.32)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50);

  final Paint _paint3 = Paint()
    ..color = AppTheme.pebbleLight.withValues(alpha: 0.32)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 50);

  _DriftPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final double cycle = animationValue * 2 * math.pi;

    // Simulate zenDrift (translate + scale)
    final double driftX = math.sin(cycle) * 14;
    final double driftY = math.cos(cycle) * -18;

    // Blob 1
    final double b1x = size.width - 90 + driftX;
    final double b1y = -70 + driftY;
    
    // Blob 2
    final double b2x = -110 - driftX;
    final double b2y = size.height * 0.88 - driftY;

    // Blob 3
    final double b3x = size.width - 70 + driftX * 0.5;
    final double b3y = size.height * 0.42 + driftY * 0.5;

    canvas.drawCircle(Offset(b1x, b1y), 170, _paint1);
    canvas.drawCircle(Offset(b2x, b2y), 140, _paint2);
    canvas.drawCircle(Offset(b3x, b3y), 110, _paint3);
  }

  @override
  bool shouldRepaint(covariant _DriftPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
