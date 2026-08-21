import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BtnPrimaryZen extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;

  const BtnPrimaryZen({
    Key? key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 22),
        decoration: BoxDecoration(
          color: AppTheme.terracotta,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(32),
            topRight: Radius.circular(14),
            bottomRight: Radius.circular(30),
            bottomLeft: Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.oak.withValues(alpha: 0.1),
              blurRadius: 34,
              offset: const Offset(0, 14),
            ),
            BoxShadow(
              color: AppTheme.oak.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          ],
        ),
        alignment: Alignment.center,
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : Text(
                text,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
              ),
      ),
    );
  }
}

class BtnOutlineZen extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const BtnOutlineZen({
    Key? key,
    required this.text,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(30),
            bottomRight: Radius.circular(14),
            bottomLeft: Radius.circular(32),
          ),
          border: Border.all(color: AppTheme.oak.withValues(alpha: 0.14)),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: AppTheme.oak,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
        ),
      ),
    );
  }
}

class IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isDanger;

  const IconBtn({
    Key? key,
    required this.icon,
    required this.onTap,
    this.isDanger = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isDanger ? AppTheme.dangerSoft : AppTheme.surface,
          borderRadius: const BorderRadius.all(Radius.circular(20)),
          border: isDanger ? null : Border.all(color: AppTheme.oak.withValues(alpha: 0.14)),
        ),
        child: Icon(
          icon,
          color: isDanger ? AppTheme.danger : AppTheme.oak,
          size: 20,
        ),
      ),
    );
  }
}
