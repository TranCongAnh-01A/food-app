import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math' as math;
import 'package:material_symbols_icons/symbols.dart';
import '../../../backend/models/recipe.dart';
import '../../../backend/providers/app_providers.dart';
import '../../../backend/models/category.dart';
import '../../core_ui/theme/app_theme.dart';
import '../../core_ui/widgets/magic_effects.dart';
import '../../core_ui/widgets/zen_buttons.dart';
import '../../core_ui/utils/app_toast.dart';
import '../recipe_detail/recipe_detail_screen.dart';

class RandomizerScreen extends ConsumerStatefulWidget {
  const RandomizerScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<RandomizerScreen> createState() => _RandomizerScreenState();
}

class _RandomizerScreenState extends ConsumerState<RandomizerScreen> with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _flipController;
  late AnimationController _summonController;
  late AnimationController _shineController;
  late AnimationController _petalsController;
  late Animation<double> _flipAnimation;

  bool _isRevealed = false;
  bool _isSummoning = false;
  bool _isBusy = false;

  int _selectedFilterIndex = 0;
  Recipe? _randomRecipe;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOut),
    );

    _summonController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _shineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _petalsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    _flipController.dispose();
    _summonController.dispose();
    _shineController.dispose();
    _petalsController.dispose();
    super.dispose();
  }

  List<Recipe> _getFilteredRecipes() {
    final recipes = ref.read(recipesProvider);
    final categories = ref.read(categoriesProvider);

    if (_selectedFilterIndex == 0 || _selectedFilterIndex > categories.length) return recipes;
    
    final selectedCat = categories[_selectedFilterIndex - 1];
    return recipes.where((r) => r.categoryId == selectedCat.id).toList();
  }

  void _magicReveal() async {
    if (_isBusy || _isRevealed) return;
    
    final validRecipes = _getFilteredRecipes();
    if (validRecipes.isEmpty) {
      AppToast.show(context, "Chưa có món ăn nào trong mục này để bốc thăm!", isError: true);
      return;
    }

    setState(() {
      _isBusy = true;
      _isSummoning = true;
      _randomRecipe = validRecipes[math.Random().nextInt(validRecipes.length)];
    });

    _summonController.forward(from: 0);
    await Future.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    
    setState(() => _isSummoning = false);
    _flipController.forward();
    await Future.delayed(const Duration(milliseconds: 500)); 
    if (!mounted) return;
    
    _shineController.forward(from: 0);
    _petalsController.forward(from: 0);
    
    setState(() {
      _isRevealed = true;
      _isBusy = false;
    });
  }

  void _drawAnother() async {
    if (_isBusy || !_isRevealed) return;
    setState(() => _isBusy = true);
    
    await _flipController.reverse();
    setState(() {
      _isRevealed = false;
      _isBusy = false;
      _randomRecipe = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    final int filterCount = categories.length + 1;

    return Container(
      color: Colors.transparent,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Symbols.auto_awesome, color: AppTheme.oak),
                  const SizedBox(width: 8),
                  Hero(
                    tag: 'random_title',
                    child: Text(
                      "Gacha Món Ăn",
                      style: Theme.of(context).textTheme.displayMedium?.copyWith(fontSize: 22, fontStyle: FontStyle.italic),
                    ),
                  ),
                ],
              ),
            ),
            
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10).copyWith(bottom: 100),
                children: [
                  Text("Chạm để vũ trụ mách bảo bạn hôm nay ăn gì 🌙", textAlign: TextAlign.center, style: TextStyle(color: AppTheme.pebble)),
                  const SizedBox(height: 20),
                  
                  // Filter
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Symbols.filter_alt, color: AppTheme.oak, size: 16),
                      const SizedBox(width: 6),
                      const Text("Lọc theo phân loại", style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.oak)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: filterCount,
                      itemBuilder: (context, index) {
                        final isSelected = index == _selectedFilterIndex;
                        return GestureDetector(
                          onTap: () {
                            setState(() => _selectedFilterIndex = index);
                            if (_isRevealed) _drawAnother();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            margin: const EdgeInsets.only(right: 8),
                            padding: EdgeInsets.symmetric(horizontal: isSelected ? 16 : 12),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected ? AppTheme.terracottaSoft : AppTheme.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: isSelected ? Colors.transparent : AppTheme.oak.withValues(alpha: 0.14),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(index == 0 ? "✨" : categories[index - 1].icon, style: const TextStyle(fontSize: 15)),
                                AnimatedSize(
                                  duration: const Duration(milliseconds: 260),
                                  curve: Curves.easeInOut,
                                  alignment: Alignment.centerLeft,
                                  child: isSelected 
                                    ? Padding(
                                        padding: const EdgeInsets.only(left: 6),
                                        child: Text(
                                          index == 0 ? "Tất cả" : categories[index - 1].name,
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
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 50),
                  
                  // Tarot Card Stage
                  Center(
                    child: SizedBox(
                      width: 250,
                      height: 380,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          // Shadow
                          Positioned(
                            bottom: -15,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 800),
                              curve: Curves.easeOutCubic,
                              width: _isRevealed ? 220 : 160,
                              height: 25,
                              decoration: BoxDecoration(
                                color: AppTheme.oak.withValues(alpha: _isRevealed ? 0.15 : 0.2),
                                borderRadius: BorderRadius.circular(50),
                                boxShadow: [
                                  BoxShadow(color: AppTheme.oak.withValues(alpha: 0.1), blurRadius: 15)
                                ]
                              ),
                            ),
                          ),
                          
                          SummonGlowWidget(animation: _summonController),
                          BurstSparklesWidget(animation: _summonController),
                          FallingPetalsWidget(controller: _petalsController),

                          // The Card
                          SummonShakeWidget(
                            animation: _summonController,
                            child: AnimatedBuilder(
                              animation: Listenable.merge([_floatController, _flipController]),
                              builder: (context, child) {
                                final floatOffset = _isRevealed ? 0.0 : math.sin(_floatController.value * math.pi) * 12;
                                return Transform.translate(
                                  offset: Offset(0, -10 + floatOffset),
                                  child: Transform(
                                    transform: Matrix4.identity()
                                      ..setEntry(3, 2, 0.0015)
                                      ..rotateY(_flipAnimation.value * math.pi),
                                    alignment: Alignment.center,
                                    child: GestureDetector(
                                      onTap: () {
                                        if (!_isRevealed && !_isSummoning) _magicReveal();
                                      },
                                      child: Container(
                                        width: 220,
                                        height: 350,
                                        decoration: BoxDecoration(
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(32),
                                            topRight: Radius.circular(14),
                                            bottomRight: Radius.circular(30),
                                            bottomLeft: Radius.circular(16),
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppTheme.oak.withValues(alpha: 0.15),
                                              blurRadius: 25,
                                              offset: const Offset(0, 15)
                                            )
                                          ]
                                        ),
                                        child: _flipAnimation.value <= 0.5
                                            ? _buildCardBack()
                                            : Transform(
                                                transform: Matrix4.rotationY(math.pi),
                                                alignment: Alignment.center,
                                                child: FrontShineRevealWidget(
                                                  animation: _shineController,
                                                  child: _buildCardFront(categories),
                                                )
                                              ),
                                      ),
                                    ),
                                  ),
                                );
                              }
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 25),
                  
                  Text(
                    _isSummoning ? "✨ Đang triệu hồi..." 
                    : (_isRevealed ? "🌸 Vũ trụ đã chọn cho bạn" : "✦ Chạm vào lá bài ✦"),
                    textAlign: TextAlign.center, 
                    style: const TextStyle(
                      color: AppTheme.terracotta, 
                      fontStyle: FontStyle.italic, 
                      fontWeight: FontWeight.bold,
                      fontSize: 15
                    )
                  ),
                  
                  const SizedBox(height: 25),
                  
                  AnimatedOpacity(
                    opacity: _isRevealed && !_isBusy ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 500),
                    child: _isRevealed ? Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: BtnOutlineZen(
                              text: "Rút lá khác",
                              onPressed: _drawAnother,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: BtnPrimaryZen(
                              text: "Xem công thức",
                              onPressed: () {
                                if (_randomRecipe != null) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => RecipeDetailScreen(recipe: _randomRecipe!),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ) : const SizedBox(height: 45),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildCardBack() {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(32),
        topRight: Radius.circular(14),
        bottomRight: Radius.circular(30),
        bottomLeft: Radius.circular(16),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/card_sakura.jpg',
            fit: BoxFit.fill,
          ),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 2),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(32),
                topRight: Radius.circular(14),
                bottomRight: Radius.circular(30),
                bottomLeft: Radius.circular(16),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCardFront(List<Category> categories) {
    if (_randomRecipe == null) return const SizedBox();
    
    final cat = categories.where((c) => c.id == _randomRecipe!.categoryId).firstOrNull;
    final catName = cat != null ? "${cat.icon} ${cat.name}" : "Khác";

    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(32),
        topRight: Radius.circular(14),
        bottomRight: Radius.circular(30),
        bottomLeft: Radius.circular(16),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.file(
            File(_randomRecipe!.imagePath),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(color: AppTheme.pebbleLightest, child: const Icon(Symbols.broken_image, color: AppTheme.pebble));
            },
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 180,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AppTheme.ink.withValues(alpha: 0.8)],
                )
              ),
            ),
          ),
          Positioned(
            bottom: 16,
            left: 12,
            right: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.terracotta.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.4))
                  ),
                  child: Text(catName, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 8),
                Text(
                  _randomRecipe!.name, 
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 17, height: 1.2, color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text("${_randomRecipe!.difficulty} • ${_randomRecipe!.rating > 0 ? '${_randomRecipe!.rating} ⭐' : 'Chưa có'}", style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(32),
                topRight: Radius.circular(14),
                bottomRight: Radius.circular(30),
                bottomLeft: Radius.circular(16),
              ),
            ),
          )
        ],
      ),
    );
  }
}