import 'package:isar/isar.dart';

part 'recipe.g.dart';

@collection
class Recipe {
  Id id = Isar.autoIncrement;

  late String name;

  // Link to a Category
  late int categoryId;
  
  // Stored image path in local storage (path_provider)
  late String imagePath;
  
  // Rating 1 - 5 stars
  int rating = 0;
  
  // Number of times cooked
  int cookCount = 0;
  
  // "Dễ", "Trung bình", "Khó"
  String difficulty = "Chưa rõ";
  
  // Ghi chú rút kinh nghiệm sau khi nấu
  String notes = "";
  
  // Danh sách nguyên liệu
  List<String> ingredients = [];
  
  // Các bước thực hiện
  List<String> instructions = [];
}
