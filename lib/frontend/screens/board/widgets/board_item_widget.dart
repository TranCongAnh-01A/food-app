import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../../backend/models/board_item.dart';
import '../../../core_ui/theme/app_theme.dart';
import 'animated_strikethrough_text.dart';

class BoardItemWidget extends StatefulWidget {
  final BoardItem? item;
  final String itemType; // "text" hoặc "grocery"
  final Function(String content) onSaveNew;
  final Function(int id)? onToggleCheck;
  final Function(int id, String newContent)? onUpdate;
  final Function(int id)? onDelete;
  final VoidCallback? onCancelNew;

  const BoardItemWidget({
    super.key,
    this.item,
    required this.itemType,
    required this.onSaveNew,
    this.onToggleCheck,
    this.onUpdate,
    this.onDelete,
    this.onCancelNew,
  });

  @override
  State<BoardItemWidget> createState() => _BoardItemWidgetState();
}

class _BoardItemWidgetState extends State<BoardItemWidget> {
  late bool _isEditing;
  bool _showActions = false;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.item == null;
    _controller = TextEditingController(text: widget.item?.content ?? '');
  }

  @override
  void didUpdateWidget(covariant BoardItemWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.item?.content != oldWidget.item?.content) {
      if (!_isEditing) {
        _controller.text = widget.item?.content ?? '';
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleCommit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      if (widget.item == null) {
        widget.onCancelNew?.call();
      } else {
        setState(() => _isEditing = false);
      }
      return;
    }

    if (widget.item == null) {
      widget.onSaveNew(text);
    } else {
      widget.onUpdate?.call(widget.item!.id, text);
      setState(() {
        _isEditing = false;
        _showActions = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. CHẾ ĐỘ ĐANG NHẬP / SỬA (EDITING MODE)
    if (_isEditing) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.oak.withValues(alpha: 0.4), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppTheme.ink.withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (widget.itemType == 'grocery')
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Icon(Symbols.shopping_bag, size: 20, color: AppTheme.oak.withValues(alpha: 0.6)),
              ),
            Expanded(
              child: TextField(
                controller: _controller,
                maxLines: null, // Tự động xuống dòng không giới hạn khi đụng mép phải
                autofocus: true,
                style: const TextStyle(fontFamily: 'Karla', fontSize: 16, color: AppTheme.ink),
                decoration: InputDecoration(
                  hintText: widget.itemType == 'grocery' ? "Nhập tên đồ cần mua (VD: Muối...)" : "Ghi chép tự do...",
                  hintStyle: TextStyle(fontFamily: 'Karla', color: AppTheme.pebble.withValues(alpha: 0.7)),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Nút Tích bên ngoài ô text để hoàn tất
            GestureDetector(
              onTap: _handleCommit,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.matcha,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.matcha.withValues(alpha: 0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                child: const Icon(Symbols.check, size: 20, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    }

    // 2. CHẾ ĐỘ HIỂN THỊ BÌNH THƯỜNG / ẤN ĐÈ CÓ ACTION
    final item = widget.item!;
    final isGrocery = widget.itemType == 'grocery';

    return GestureDetector(
      onLongPress: () {
        // Ấn đè vào ô để hiện 2 icon Sửa / Xóa kế bên
        setState(() => _showActions = !_showActions);
      },
      onTap: () {
        if (_showActions) {
          setState(() => _showActions = false);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: _showActions ? AppTheme.bgDeep.withValues(alpha: 0.7) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: _showActions ? Border.all(color: AppTheme.oak.withValues(alpha: 0.3)) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nếu là Mua Đồ: Ô Tích Checkbox thiền mộc
            if (isGrocery) ...[
              GestureDetector(
                onTap: () => widget.onToggleCheck?.call(item.id),
                child: Container(
                  margin: const EdgeInsets.only(right: 12, top: 2),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: item.isChecked ? AppTheme.matcha : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: item.isChecked ? AppTheme.matcha : AppTheme.oak.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                  child: item.isChecked
                      ? const Icon(Symbols.check, size: 16, color: Colors.white, fontWeight: FontWeight.bold)
                      : null,
                ),
              ),
            ],

            // Nội dung văn bản hoặc Gạch ngang hoạt hình
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: isGrocery
                    ? AnimatedStrikethroughText(
                        text: item.content,
                        isChecked: item.isChecked,
                      )
                    : Text(
                        item.content,
                        style: const TextStyle(
                          fontFamily: 'Karla',
                          fontSize: 16,
                          color: AppTheme.ink,
                          height: 1.45,
                        ),
                        softWrap: true,
                      ),
              ),
            ),

            // 2 icon Sửa / Xóa xuất hiện kế bên khi Ấn Đè (Long Press)
            if (_showActions)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(width: 8),
                  // Nút Sửa
                  InkWell(
                    onTap: () {
                      setState(() {
                        _isEditing = true;
                        _showActions = false;
                      });
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(Symbols.edit, size: 20, color: AppTheme.oak.withValues(alpha: 0.85)),
                    ),
                  ),
                  const SizedBox(width: 4),
                  // Nút Xóa
                  InkWell(
                    onTap: () => widget.onDelete?.call(item.id),
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Symbols.delete, size: 20, color: AppTheme.danger),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
