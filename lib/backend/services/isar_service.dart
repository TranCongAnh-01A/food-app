import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../models/category.dart';
import '../models/recipe.dart';
import '../models/board_item.dart';

class IsarService {
  late Future<Isar> db;

  IsarService() {
    _initDB();
  }

  void _initDB() {
    db = openDB();
  }

  Future<void> closeAndReopenDB(Function() fileOperation) async {
    // 1. Lấy instance hiện tại
    final isar = await db;
    
    // 2. Đóng database
    await isar.close();
    
    // 3. Thực hiện thao tác file (VD: giải nén đè file)
    await fileOperation();
    
    // 4. Mở lại database
    _initDB();
    await db;
  }

  Future<Isar> openDB() async {
    if (Isar.instanceNames.isEmpty) {
      final dir = await getApplicationDocumentsDirectory();
      return await Isar.open(
        [CategorySchema, RecipeSchema, BoardItemSchema],
        directory: dir.path,
      );
    }
    return Future.value(Isar.getInstance());
  }

  Future<void> exportDB(String targetPath) async {
    final isar = await db;
    await isar.copyToFile(targetPath);
  }

  // ============== CATEGORY ==============

  Future<void> saveCategory(Category newCategory) async {
    final isar = await db;
    isar.writeTxnSync<int>(() => isar.categorys.putSync(newCategory));
  }

  Future<List<Category>> getAllCategories() async {
    final isar = await db;
    final categories = await isar.categorys.where().findAll();
    
    // Nếu chưa có data thì seed data cơ bản
    if (categories.isEmpty) {
      final defaultCategories = [
        Category()..name = "Nước uống"..icon = "🍹"..isFixed = true,
        Category()..name = "Đồ ngọt"..icon = "🧁"..isFixed = true,
        Category()..name = "Đồ mặn"..icon = "🍲"..isFixed = true,
      ];
      
      isar.writeTxnSync(() {
        isar.categorys.putAllSync(defaultCategories);
      });
      return defaultCategories;
    }
    
    return categories;
  }

  Future<void> deleteCategory(int id) async {
    final isar = await db;
    final cat = await isar.categorys.get(id);
    // Không cho phép xóa category fixed
    if (cat != null && !cat.isFixed) {
      isar.writeTxnSync(() {
        // Tìm category mặc định đầu tiên
        final defaultCat = isar.categorys.filter().isFixedEqualTo(true).findFirstSync();
        if (defaultCat != null) {
          // Lấy tất cả công thức thuộc category sắp xóa
          final recipesToUpdate = isar.recipes.filter().categoryIdEqualTo(id).findAllSync();
          for (var r in recipesToUpdate) {
            r.categoryId = defaultCat.id;
            isar.recipes.putSync(r);
          }
        }
        isar.categorys.deleteSync(id);
      });
    }
  }

  // ============== RECIPE ==============

  Future<void> saveRecipe(Recipe newRecipe) async {
    final isar = await db;
    isar.writeTxnSync(() => isar.recipes.putSync(newRecipe));
  }

  Future<List<Recipe>> getAllRecipes() async {
    final isar = await db;
    return await isar.recipes.where().findAll();
  }

  Future<void> deleteRecipe(int id) async {
    final isar = await db;
    isar.writeTxnSync(() => isar.recipes.deleteSync(id));
  }

  // Tính năng đánh giá sao & số lần nấu
  Future<void> updateCookCount(int id) async {
    final isar = await db;
    final recipe = await isar.recipes.get(id);
    if (recipe != null) {
      recipe.cookCount += 1;
      isar.writeTxnSync(() => isar.recipes.putSync(recipe));
    }
  }

  Future<void> updateRating(int id, int rating) async {
    final isar = await db;
    final recipe = await isar.recipes.get(id);
    if (recipe != null) {
      recipe.rating = rating;
      isar.writeTxnSync(() => isar.recipes.putSync(recipe));
    }
  }

  Future<void> reviewRecipe(int id, int rating, String difficulty, String notes) async {
    final isar = await db;
    final recipe = await isar.recipes.get(id);
    if (recipe != null) {
      recipe.rating = rating;
      recipe.difficulty = difficulty;
      recipe.notes = notes;
      recipe.cookCount += 1;
      isar.writeTxnSync(() => isar.recipes.putSync(recipe));
    }
  }

  // ============== BOARD ITEMS ==============

  Future<void> saveBoardItem(BoardItem item) async {
    final isar = await db;
    isar.writeTxnSync<int>(() => isar.boardItems.putSync(item));
  }

  Future<List<BoardItem>> getAllBoardItems() async {
    final isar = await db;
    return await isar.boardItems.where().sortByCreatedAtDesc().findAll();
  }

  Future<void> toggleCheckBoardItem(int id) async {
    final isar = await db;
    final item = await isar.boardItems.get(id);
    if (item != null && item.itemType == "grocery") {
      item.isChecked = !item.isChecked;
      isar.writeTxnSync(() => isar.boardItems.putSync(item));
    }
  }

  Future<void> updateBoardItemContent(int id, String content) async {
    final isar = await db;
    final item = await isar.boardItems.get(id);
    if (item != null) {
      item.content = content;
      isar.writeTxnSync(() => isar.boardItems.putSync(item));
    }
  }

  Future<void> deleteBoardItem(int id) async {
    final isar = await db;
    isar.writeTxnSync(() => isar.boardItems.deleteSync(id));
  }
}
