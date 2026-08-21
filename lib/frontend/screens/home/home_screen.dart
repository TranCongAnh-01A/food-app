import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../backend/providers/app_providers.dart';
import '../../../backend/models/recipe.dart';
import '../../core_ui/theme/app_theme.dart';
import '../../core_ui/widgets/ceramic_card.dart';
import '../recipe_detail/recipe_detail_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedCategoryIndex = 0;
  String _searchQuery = "";

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) {
      return "Chào buổi sáng 🌸";
    } else if (hour < 18) {
      return "Chào buổi chiều 🌸";
    } else {
      return "Chào buổi tối 🌸";
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipes = ref.watch(recipesProvider);
    final categories = ref.watch(categoriesProvider);

    final int categoryCount = categories.length + 1;

    List<Recipe> filteredRecipes = recipes;
    if (_selectedCategoryIndex > 0) {
      final selectedCat = categories[_selectedCategoryIndex - 1];
      filteredRecipes = recipes
          .where((r) => r.categoryId == selectedCat.id)
          .toList();
    }
    if (_searchQuery.isNotEmpty) {
      filteredRecipes = filteredRecipes
          .where(
            (r) => r.name.toLowerCase().contains(_searchQuery.toLowerCase()),
          )
          .toList();
    }

    return SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Lưu giữ hương vị...",
                          style: Theme.of(
                            context,
                          ).textTheme.displayLarge?.copyWith(fontSize: 26),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _getGreeting(),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppTheme.pebble),
                        ),
                      ],
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 10,
                    ),
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: AppTheme.oak.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 18),
                          const Icon(
                            Symbols.search,
                            color: AppTheme.pebble,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              onChanged: (value) {
                                setState(() {
                                  _searchQuery = value;
                                });
                              },
                              style: const TextStyle(
                                color: AppTheme.ink,
                                fontSize: 15,
                              ),
                              decoration: const InputDecoration(
                                hintText: "Tìm công thức yêu thích...",
                                hintStyle: TextStyle(color: AppTheme.pebble),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(
                    height: 60,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 19),
                      scrollDirection: Axis.horizontal,
                      itemCount: categoryCount,
                      itemBuilder: (context, index) {
                        final isSelected = index == _selectedCategoryIndex;
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 10,
                          ),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedCategoryIndex = index;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 260),
                              padding: EdgeInsets.symmetric(
                                horizontal: isSelected ? 20 : 15,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.terracottaSoft
                                    : AppTheme.surface,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: isSelected
                                      ? Colors.transparent
                                      : AppTheme.oak.withValues(alpha: 0.14),
                                  width: 1.5,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: AppTheme.oak.withValues(
                                            alpha: 0.08,
                                          ),
                                          blurRadius: 10,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    index == 0
                                        ? "✨"
                                        : categories[index - 1].icon,
                                    style: const TextStyle(fontSize: 15),
                                  ),
                                  AnimatedSize(
                                    duration: const Duration(milliseconds: 260),
                                    curve: Curves.easeInOut,
                                    alignment: Alignment.centerLeft,
                                    child: isSelected
                                        ? Padding(
                                            padding: const EdgeInsets.only(
                                              left: 6,
                                            ),
                                            child: Text(
                                              index == 0
                                                  ? "Tất cả"
                                                  : categories[index - 1].name,
                                              style: const TextStyle(
                                                color: AppTheme.ink,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13,
                                              ),
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 15,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Symbols.favorite,
                          color: AppTheme.terracotta,
                          size: 20,
                          fill: 1,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "Công thức yêu thích",
                          style: Theme.of(
                            context,
                          ).textTheme.titleLarge?.copyWith(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (filteredRecipes.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Column(
                  children: [
                    Icon(
                      Symbols.restaurant_menu,
                      size: 64,
                      color: AppTheme.pebble.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Chưa có công thức nào.\nHãy thêm món mới nhé! 🍳",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.pebble, fontSize: 15),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final recipe = filteredRecipes[index];
                  final category = categories
                      .where((c) => c.id == recipe.categoryId)
                      .firstOrNull;
                  return CeramicCard(
                    recipe: recipe,
                    category: category,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              RecipeDetailScreen(recipe: recipe),
                        ),
                      );
                    },
                  );
                }, childCount: filteredRecipes.length),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
    );
  }
}
