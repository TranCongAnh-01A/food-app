import 'dart:io';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../backend/models/recipe.dart';
import '../../../backend/models/category.dart';
import '../theme/app_theme.dart';

class CeramicCard extends StatelessWidget {
  final Recipe recipe;
  final Category? category;
  final VoidCallback onTap;

  const CeramicCard({
    super.key,
    required this.recipe,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Kiểm tra đường dẫn trên RAM (O(1), 0ms) thay vì gọi existsSync() chặn UI Thread
    final hasImagePath = recipe.imagePath.trim().isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsets.all(16),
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
            BoxShadow(
              color: AppTheme.oak.withValues(alpha: 0.1),
              blurRadius: 34,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(30),
                    bottomRight: Radius.circular(14),
                    bottomLeft: Radius.circular(32),
                  ),
                  child: hasImagePath
                      ? Image.file(
                          File(recipe.imagePath),
                          width: double.infinity,
                          height: 180,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                            _buildImagePlaceholder(),
                        )
                      : _buildImagePlaceholder(),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppTheme.terracotta,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(18),
                        topRight: Radius.circular(10),
                        bottomRight: Radius.circular(18),
                        bottomLeft: Radius.circular(10),
                      ),
                    ),
                    child: const Icon(Symbols.bookmark, color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              recipe.name,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Symbols.sell, size: 14, color: AppTheme.pebble),
                const SizedBox(width: 4),
                Text(
                  category?.name ?? "Chưa phân loại",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(width: 15),
                const Icon(Symbols.star, size: 14, color: AppTheme.terracotta),
                const SizedBox(width: 4),
                Text(
                  recipe.rating > 0 ? "${recipe.rating} sao" : "Chưa đánh giá",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(width: 15),
                const Icon(Symbols.speed, size: 14, color: AppTheme.pebble),
                const SizedBox(width: 4),
                Text(
                  recipe.difficulty,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 180,
      color: AppTheme.pebbleLightest,
      child: const Icon(Symbols.broken_image, size: 50, color: AppTheme.pebble),
    );
  }
}
