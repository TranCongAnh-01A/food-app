import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../backend/models/recipe.dart';
import '../../../backend/providers/app_providers.dart';
import '../../core_ui/theme/app_theme.dart';
import '../../core_ui/widgets/app_background.dart';
import '../../core_ui/widgets/zen_buttons.dart';
import '../../core_ui/utils/app_toast.dart';
import '../add_recipe/add_recipe_screen.dart';

class RecipeDetailScreen extends ConsumerStatefulWidget {
  final Recipe recipe;

  const RecipeDetailScreen({
    super.key,
    required this.recipe,
  });

  @override
  ConsumerState<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends ConsumerState<RecipeDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final recipes = ref.watch(recipesProvider);
    final currentRecipe = recipes.firstWhere((r) => r.id == widget.recipe.id, orElse: () => widget.recipe);

    return Scaffold(
      backgroundColor: Colors.transparent, 
      body: Stack(
        children: [
          const AppBackground(isActive: false, child: SizedBox.expand()),
          
          CustomScrollView(
            slivers: [
              // Hero Image
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                backgroundColor: Colors.transparent,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceSoft.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.pebbleLight),
                      ),
                      child: const Icon(Symbols.arrow_back, color: AppTheme.oak),
                    ),
                  ),
                ),
                actions: [
                    // Edit button
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0, top: 8.0, bottom: 8.0),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => AddRecipeScreen(recipeToEdit: currentRecipe)),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceSoft.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.pebbleLight),
                          ),
                          child: const Icon(Symbols.edit, color: AppTheme.oak, size: 20),
                        ),
                      ),
                    ),
                    // Delete button
                    Padding(
                      padding: const EdgeInsets.only(right: 16.0, top: 8.0, bottom: 8.0),
                      child: GestureDetector(
                        onTap: () => _confirmDelete(context, currentRecipe),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.dangerSoft.withValues(alpha: 0.6),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.dangerSoft),
                          ),
                          child: const Icon(Symbols.delete, color: AppTheme.danger, size: 20),
                        ),
                      ),
                    ),
                  ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Kiểm tra đường dẫn trên RAM (O(1)) thay vì gọi existsSync() chặn UI Thread
                      currentRecipe.imagePath.trim().isNotEmpty
                        ? Image.file(
                            File(currentRecipe.imagePath),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(color: AppTheme.pebbleLightest, child: const Icon(Symbols.broken_image, size: 50, color: AppTheme.pebble));
                            },
                          )
                        : Container(color: AppTheme.pebbleLightest, child: const Icon(Symbols.broken_image, size: 50, color: AppTheme.pebble)),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: 130,
                        child: Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, AppTheme.bg],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24).copyWith(top: 10),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(32),
                          topRight: Radius.circular(14),
                          bottomRight: Radius.circular(30),
                          bottomLeft: Radius.circular(16),
                        ),
                        border: Border.all(color: AppTheme.oak.withValues(alpha: 0.14)),
                        boxShadow: [
                          BoxShadow(color: AppTheme.oak.withValues(alpha: 0.1), blurRadius: 34, offset: const Offset(0, 14))
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            currentRecipe.name,
                            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontSize: 28,
                              color: AppTheme.oak,
                            ),
                          ),
                          const SizedBox(height: 15),
                          
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatItem(Symbols.speed, "Độ khó", currentRecipe.difficulty),
                              _buildStatItem(Symbols.star, "Đánh giá", currentRecipe.rating > 0 ? "${currentRecipe.rating}/5" : "Chưa có"),
                              _buildStatItem(Symbols.restaurant, "Đã nấu", "${currentRecipe.cookCount} lần"),
                            ],
                          ),
                          
                          const SizedBox(height: 30),
                          
                          // Ingredients
                          if (currentRecipe.ingredients.isNotEmpty) ...[
                            _buildSectionTitle("🥬 Nguyên liệu"),
                            const SizedBox(height: 10),
                            ...currentRecipe.ingredients.map((item) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text("• ", style: TextStyle(color: AppTheme.terracotta, fontSize: 16, fontWeight: FontWeight.bold)),
                                      Expanded(child: Text(item, style: const TextStyle(color: AppTheme.ink, fontSize: 15, height: 1.5))),
                                    ],
                                  ),
                                )),
                            const SizedBox(height: 25),
                          ],

                          // Instructions
                          if (currentRecipe.instructions.isNotEmpty) ...[
                            _buildSectionTitle("🍳 Cách chế biến"),
                            const SizedBox(height: 10),
                            ...currentRecipe.instructions.asMap().entries.map((entry) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        margin: const EdgeInsets.only(right: 12, top: 2),
                                        decoration: BoxDecoration(
                                          color: AppTheme.terracottaSoft.withValues(alpha: 0.4),
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Text("${entry.key + 1}", style: const TextStyle(color: AppTheme.terracottaDeep, fontWeight: FontWeight.bold, fontSize: 12)),
                                      ),
                                      Expanded(child: Text(entry.value, style: const TextStyle(color: AppTheme.ink, fontSize: 15, height: 1.5))),
                                    ],
                                  ),
                                )),
                            const SizedBox(height: 35),
                          ],
                          
                          // Notes
                          if (currentRecipe.notes.isNotEmpty) ...[
                            _buildSectionTitle("📝 Ghi chú rút kinh nghiệm"),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceSoft,
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(color: AppTheme.pebbleLight),
                              ),
                              child: Text(
                                currentRecipe.notes,
                                style: const TextStyle(color: AppTheme.ink, fontSize: 14, fontStyle: FontStyle.italic),
                              ),
                            ),
                            const SizedBox(height: 35),
                          ],
                          
                          BtnPrimaryZen(
                            text: "Xác nhận đã nấu xong 🍳",
                            onPressed: () {
                              _showReviewBottomSheet(context, currentRecipe);
                            },
                          ),
                          
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.terracotta, size: 28),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.pebble,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppTheme.oak,
          ),
        )
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppTheme.oak,
      ),
    );
  }

  void _showReviewBottomSheet(BuildContext context, Recipe currentRecipe) {
    int tempRating = currentRecipe.rating;
    String tempDiff = currentRecipe.difficulty == "Chưa rõ" ? "🌱 Dễ" : currentRecipe.difficulty;
    final notesController = TextEditingController(text: currentRecipe.notes);
    bool isSaving = false;
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      "Đánh Giá Món Ăn 🧑‍🍳",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.oak),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    
                    // Rating
                    const Text("Đánh giá của bạn:", style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.ink)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return GestureDetector(
                          onTap: () => setModalState(() => tempRating = index + 1),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: Icon(
                              index < tempRating ? Symbols.star : Symbols.star,
                              color: index < tempRating ? AppTheme.terracotta : AppTheme.pebbleLight,
                              fill: index < tempRating ? 1 : 0,
                              size: 40,
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),
                    
                    // Difficulty
                    const Text("Độ khó thực tế:", style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.ink)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: ["🌱 Dễ", "⚡ Trung bình", "🔥 Khó"].map((diff) {
                        final isSelected = tempDiff == diff;
                        return GestureDetector(
                          onTap: () => setModalState(() => tempDiff = diff),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? AppTheme.terracottaSoft.withValues(alpha: 0.3) : AppTheme.surfaceSoft,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: isSelected ? AppTheme.terracotta : Colors.transparent),
                            ),
                            child: Text(diff, style: TextStyle(color: isSelected ? AppTheme.terracottaDeep : AppTheme.pebble)),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    
                    // Notes
                    const Text("Ghi chú rút kinh nghiệm (Tùy chọn):", style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.ink)),
                    const SizedBox(height: 10),
                    TextField(
                      controller: notesController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: "VD: Lần sau cho ít muối hơn...",
                        filled: true,
                        fillColor: AppTheme.surfaceSoft,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 30),
                    
                    // Save Button
                    BtnPrimaryZen(
                      text: isSaving ? "Đang lưu..." : "Hoàn tất 🍳",
                      onPressed: () async {
                        setModalState(() => isSaving = true);
                        await ref.read(recipesProvider.notifier).reviewRecipe(
                          currentRecipe.id, tempRating, tempDiff, notesController.text.trim()
                        );
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        AppToast.show(context, "Đã lưu đánh giá! Chúc mừng bạn đã hoàn thành món ăn!");
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }
    );
  }

  void _confirmDelete(BuildContext context, Recipe recipe) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text("Xóa công thức?", style: TextStyle(color: AppTheme.oak)),
        content: Text("Bạn có chắc chắn muốn xóa '${recipe.name}' không? Hành động này không thể hoàn tác.", style: const TextStyle(color: AppTheme.ink)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Hủy", style: TextStyle(color: AppTheme.pebble)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx); // Close dialog
              await ref.read(recipesProvider.notifier).removeRecipe(recipe.id);
              if (!context.mounted) return;
              AppToast.show(context, "Đã xóa công thức", isError: true);
              Navigator.pop(context); // Go back to Home
            },
            child: const Text("Xóa", style: TextStyle(color: AppTheme.danger, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
