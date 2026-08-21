import 'package:flutter/material.dart';
import '../../../core_ui/theme/app_theme.dart';

class AnimatedStrikethroughText extends StatefulWidget {
  final String text;
  final bool isChecked;
  final TextStyle? style;

  const AnimatedStrikethroughText({
    super.key,
    required this.text,
    required this.isChecked,
    this.style,
  });

  @override
  State<AnimatedStrikethroughText> createState() => _AnimatedStrikethroughTextState();
}

class _AnimatedStrikethroughTextState extends State<AnimatedStrikethroughText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );

    if (widget.isChecked) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedStrikethroughText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isChecked != oldWidget.isChecked) {
      if (widget.isChecked) {
        _controller.forward();
      } else {
        _controller.reverse();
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
    final baseStyle = widget.style ??
        const TextStyle(
          fontFamily: 'Karla',
          fontSize: 16,
          color: AppTheme.ink,
          height: 1.4,
        );

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        // Chuyển nhẹ màu chữ sang xám sỏi (pebble) khi được gạch tích để tạo hiệu ứng thị giác thông thoáng
        final currentStyle = baseStyle.copyWith(
          color: Color.lerp(baseStyle.color, AppTheme.pebble, _animation.value),
        );

        return CustomPaint(
          foregroundPainter: _StrikethroughPainter(
            progress: _animation.value,
            color: AppTheme.oak.withValues(alpha: 0.8 * _animation.value),
            lineHeight: (baseStyle.fontSize ?? 16) * (baseStyle.height ?? 1.4),
          ),
          child: Text(
            widget.text,
            style: currentStyle,
            softWrap: true,
          ),
        );
      },
    );
  }
}

class _StrikethroughPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double lineHeight;

  _StrikethroughPainter({
    required this.progress,
    required this.color,
    required this.lineHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    int numLines = (size.height / lineHeight).round();
    if (numLines < 1) numLines = 1;

    double progressPerLine = 1.0 / numLines;

    for (int i = 0; i < numLines; i++) {
      double lineStartProgress = i * progressPerLine;
      if (progress <= lineStartProgress) break;

      double lineProgress = ((progress - lineStartProgress) / progressPerLine).clamp(0.0, 1.0);
      double y = (i + 0.5) * (size.height / numLines);
      
      // Nét vẽ uyển chuyển từ đầu chữ (0.0) đến đuôi chữ (size.width)
      double xStart = 0.0;
      double xEnd = size.width * lineProgress;

      canvas.drawLine(Offset(xStart, y), Offset(xEnd, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StrikethroughPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
