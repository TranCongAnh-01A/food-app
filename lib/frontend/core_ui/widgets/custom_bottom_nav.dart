import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../theme/app_theme.dart';

class CustomBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabSelected;
  final VoidCallback onAddPressed;

  const CustomBottomNav({
    Key? key,
    required this.currentIndex,
    required this.onTabSelected,
    required this.onAddPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(left: 24, right: 24, bottom: 20),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(26),
              topRight: Radius.circular(26),
              bottomRight: Radius.circular(40),
              bottomLeft: Radius.circular(26),
            ),
            border: Border.all(color: AppTheme.oak.withValues(alpha: 0.14), width: 1),
            boxShadow: [
              BoxShadow(
                color: AppTheme.oak.withValues(alpha: 0.10),
                blurRadius: 34,
                offset: const Offset(0, 14),
              )
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _NavItem(
                      icon: Symbols.home,
                      isActive: currentIndex == 0,
                      onTap: () => onTabSelected(0),
                    ),
                    _NavItem(
                      icon: Symbols.casino,
                      isActive: currentIndex == 1,
                      onTap: () => onTabSelected(1),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onAddPressed,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.terracotta,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.oak.withValues(alpha: 0.1),
                        blurRadius: 34,
                        offset: const Offset(0, 14),
                      )
                    ],
                  ),
                  child: const Icon(Symbols.add, color: Colors.white, size: 28),
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _NavItem(
                      icon: Symbols.assignment,
                      isActive: currentIndex == 2,
                      onTap: () => onTabSelected(2),
                    ),
                    _NavItem(
                      icon: Symbols.person,
                      isActive: currentIndex == 3,
                      onTap: () => onTabSelected(3),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    Key? key,
    required this.icon,
    required this.isActive,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Icon(
          icon,
          color: isActive ? AppTheme.terracotta : AppTheme.pebble,
          size: isActive ? 27 : 24,
          fill: isActive ? 1 : 0,
          weight: isActive ? 400 : 300,
        ),
      ),
    );
  }
}
