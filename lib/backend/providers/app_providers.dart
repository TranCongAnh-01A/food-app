import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/isar_service.dart';
import '../services/image_service.dart';
import '../services/drive_backup_service.dart';
import '../models/category.dart';
import '../models/recipe.dart';
import '../models/board_item.dart';

// Services
final isarServiceProvider = Provider<IsarService>((ref) => IsarService());

final imageServiceProvider = Provider<ImageService>((ref) {
  return ImageService();
});

final driveBackupServiceProvider = Provider<DriveBackupService>((ref) {
  final isarService = ref.read(isarServiceProvider);
  return DriveBackupService(isarService);
});

// Categories State
class CategoriesNotifier extends StateNotifier<List<Category>> {
  final IsarService _isarService;

  CategoriesNotifier(this._isarService) : super([]) {
    loadCategories();
  }

  Future<void> loadCategories() async {
    state = await _isarService.getAllCategories();
  }

  Future<void> addCategory(Category category) async {
    await _isarService.saveCategory(category);
    await loadCategories();
  }

  Future<void> removeCategory(int id) async {
    await _isarService.deleteCategory(id);
    await loadCategories();
  }
}

final categoriesProvider = StateNotifierProvider<CategoriesNotifier, List<Category>>((ref) {
  return CategoriesNotifier(ref.read(isarServiceProvider));
});

// Recipes State
class RecipesNotifier extends StateNotifier<List<Recipe>> {
  final IsarService _isarService;

  RecipesNotifier(this._isarService) : super([]) {
    loadRecipes();
  }

  Future<void> loadRecipes() async {
    state = await _isarService.getAllRecipes();
  }

  Future<void> addRecipe(Recipe recipe) async {
    await _isarService.saveRecipe(recipe);
    await loadRecipes();
  }

  Future<void> removeRecipe(int id) async {
    await _isarService.deleteRecipe(id);
    await loadRecipes();
  }
  
  Future<void> cookRecipe(int id) async {
    await _isarService.updateCookCount(id);
    await loadRecipes();
  }
  
  Future<void> rateRecipe(int id, int rating) async {
    await _isarService.updateRating(id, rating);
    await loadRecipes();
  }

  Future<void> reviewRecipe(int id, int rating, String difficulty, String notes) async {
    await _isarService.reviewRecipe(id, rating, difficulty, notes);
    await loadRecipes();
  }
}

final recipesProvider = StateNotifierProvider<RecipesNotifier, List<Recipe>>((ref) {
  return RecipesNotifier(ref.read(isarServiceProvider));
});

// Board Items State
class BoardNotifier extends StateNotifier<List<BoardItem>> {
  final IsarService _isarService;

  BoardNotifier(this._isarService) : super([]) {
    loadBoardItems();
  }

  Future<void> loadBoardItems() async {
    state = await _isarService.getAllBoardItems();
  }

  Future<void> addItem(String itemType, String content) async {
    final newItem = BoardItem()
      ..itemType = itemType
      ..content = content
      ..createdAt = DateTime.now();
    await _isarService.saveBoardItem(newItem);
    await loadBoardItems();
  }

  Future<void> toggleCheck(int id) async {
    await _isarService.toggleCheckBoardItem(id);
    await loadBoardItems();
  }

  Future<void> updateContent(int id, String newContent) async {
    await _isarService.updateBoardItemContent(id, newContent);
    await loadBoardItems();
  }

  Future<void> removeItem(int id) async {
    await _isarService.deleteBoardItem(id);
    await loadBoardItems();
  }
}

final boardProvider = StateNotifierProvider<BoardNotifier, List<BoardItem>>((ref) {
  return BoardNotifier(ref.read(isarServiceProvider));
});
