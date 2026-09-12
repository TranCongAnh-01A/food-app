import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SoftTextField extends StatefulWidget {
  final String hint;
  final int maxLines;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  const SoftTextField({
    super.key,
    required this.hint,
    this.maxLines = 1,
    this.controller,
    this.onChanged,
  });

  @override
  State<SoftTextField> createState() => _SoftTextFieldState();
}

class _SoftTextFieldState extends State<SoftTextField>
    with SingleTickerProviderStateMixin {
  bool _isFocused = false;
  late FocusNode _focusNode;
  late AnimationController _animationController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
      if (_isFocused) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _glowAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        final isMultiline = widget.maxLines > 1;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.3 + (_glowAnimation.value * 0.2)),
            borderRadius: isMultiline
                ? BorderRadius.circular(16)
                : const BorderRadius.vertical(
                    top: Radius.circular(16),
                    bottom: Radius.circular(4),
                  ),
            border: Border(
              bottom: BorderSide(
                color: Color.lerp(
                  AppTheme.accent.withValues(alpha: 0.3),
                  AppTheme.accent,
                  _glowAnimation.value,
                )!,
                width: 2 + (_glowAnimation.value * 1), // Thicker when focused
              ),
              top: isMultiline
                  ? BorderSide(
                      color: AppTheme.accent.withValues(alpha:
                        0.3 + _glowAnimation.value * 0.2,
                      ),
                      width: 1.5,
                    )
                  : BorderSide.none,
              left: isMultiline
                  ? BorderSide(
                      color: AppTheme.accent.withValues(alpha:
                        0.3 + _glowAnimation.value * 0.2,
                      ),
                      width: 1.5,
                    )
                  : BorderSide.none,
              right: isMultiline
                  ? BorderSide(
                      color: AppTheme.accent.withValues(alpha:
                        0.3 + _glowAnimation.value * 0.2,
                      ),
                      width: 1.5,
                    )
                  : BorderSide.none,
            ),
            boxShadow: [
              if (_glowAnimation.value > 0)
                BoxShadow(
                  color: AppTheme.accent.withValues(alpha:
                    _glowAnimation.value * 0.15,
                  ),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            maxLines: widget.maxLines,
            onChanged: widget.onChanged,
            style: TextStyle(color: AppTheme.headingColor, fontSize: 15),
            cursorColor: AppTheme.accent,
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: TextStyle(color: AppTheme.bodyColor.withValues(alpha: 0.5)),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 14,
              ),
              border: InputBorder.none,
            ),
          ),
        );
      },
    );
  }
}
