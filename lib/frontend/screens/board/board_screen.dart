import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../../backend/providers/app_providers.dart';
import '../../core_ui/theme/app_theme.dart';
import '../../core_ui/widgets/app_background.dart';
import 'widgets/board_item_widget.dart';

class BoardScreen extends ConsumerStatefulWidget {
  const BoardScreen({super.key});

  @override
  ConsumerState<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends ConsumerState<BoardScreen> {
  String? _creatingItemType; // null, "text", hoặc "grocery"

  void _startCreating(String type) {
    setState(() {
      _creatingItemType = type;
    });
  }

  void _cancelCreating() {
    setState(() {
      _creatingItemType = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(boardProvider);

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: AppBackground(
        isActive: true,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 80), // Padding đáy 80 tránh cấn Bottom Navigation
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. HEADER TITLE WABI-SABI
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      Icon(Symbols.assignment, size: 28, color: AppTheme.oak.withValues(alpha: 0.85)),
                      const SizedBox(width: 10),
                      const Text(
                        "Bảng Ghi & Đi Chợ",
                        style: TextStyle(
                          fontFamily: 'Spectral',
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          fontStyle: FontStyle.italic,
                          color: AppTheme.oak,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 2. HAI NÚT HÀNH ĐỘNG Ở TRÊN BẢNG
                Row(
                  children: [
                    // Nút Thêm Text
                    Expanded(
                      child: _ActionButton(
                        icon: Symbols.edit_note,
                        label: "+ Thêm Text",
                        color: AppTheme.oak,
                        bgColor: AppTheme.surface,
                        onPressed: () => _startCreating('text'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Nút Mua Đồ
                    Expanded(
                      child: _ActionButton(
                        icon: Symbols.shopping_cart_checkout,
                        label: "+ Mua Đồ",
                        color: Colors.white,
                        bgColor: AppTheme.matcha,
                        onPressed: () => _startCreating('grocery'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 3. CHIẾC BẢNG TO TRUNG TÂM (WABI-SABI BOARD CANVAS)
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF6EE), // Nền kem sáp như bảng giấy nhám gốm mộc
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppTheme.oak.withValues(alpha: 0.35),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.ink.withValues(alpha: 0.08),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: ClipRHS(
                      borderRadius: BorderRadius.circular(21),
                      child: Column(
                        children: [
                          // Thanh kẹp bảng trang trí đỉnh đầu (Zen wooden clip)
                          Container(
                            margin: const EdgeInsets.only(top: 10, bottom: 4),
                            width: 50,
                            height: 6,
                            decoration: BoxDecoration(
                              color: AppTheme.oak.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),

                          // Danh sách các mục trong bảng
                          Expanded(
                            child: (items.isEmpty && _creatingItemType == null)
                                ? _buildEmptyBoardState()
                                : ListView(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    physics: const BouncingScrollPhysics(),
                                    children: [
                                      // Ô đang tạo mới ở phía trên cùng (nếu có)
                                      if (_creatingItemType != null)
                                        BoardItemWidget(
                                          itemType: _creatingItemType!,
                                          onSaveNew: (content) {
                                            ref.read(boardProvider.notifier).addItem(_creatingItemType!, content);
                                            _cancelCreating();
                                          },
                                          onCancelNew: _cancelCreating,
                                        ),

                                      // Danh sách các mục đã tạo
                                      ...items.map((item) => BoardItemWidget(
                                            key: ValueKey(item.id),
                                            item: item,
                                            itemType: item.itemType,
                                            onSaveNew: (_) {},
                                            onToggleCheck: (id) {
                                              ref.read(boardProvider.notifier).toggleCheck(id);
                                            },
                                            onUpdate: (id, newContent) {
                                              ref.read(boardProvider.notifier).updateContent(id, newContent);
                                            },
                                            onDelete: (id) {
                                              ref.read(boardProvider.notifier).removeItem(id);
                                            },
                                          )),
                                    ],
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyBoardState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Symbols.sticky_note_2,
              size: 56,
              color: AppTheme.pebble.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            const Text(
              "Bảng ghi đang trống nhẹ...\nHãy thêm một ghi chú hay danh sách đồ đi chợ nhé 🍃",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Karla',
                fontSize: 15,
                color: AppTheme.pebble,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget nút hành động phong cách Wabi-Sabi
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
        elevation: bgColor == AppTheme.matcha ? 3 : 1,
        shadowColor: AppTheme.ink.withValues(alpha: 0.15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: bgColor == AppTheme.surface
              ? BorderSide(color: AppTheme.oak.withValues(alpha: 0.35), width: 1.5)
              : BorderSide.none,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Karla',
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// Helper widget cắt viền tròn
class ClipRHS extends StatelessWidget {
  final BorderRadius borderRadius;
  final Widget child;

  const ClipRHS({super.key, required this.borderRadius, required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: child,
    );
  }
}
