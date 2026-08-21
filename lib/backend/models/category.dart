import 'package:isar/isar.dart';

part 'category.g.dart';

@collection
class Category {
  Id id = Isar.autoIncrement;

  late String name;
  
  late String icon; // Emoji

  bool isFixed = false; // Mặc định 3 phân loại đầu tiên (Nước, Ngọt, Mặn) là fixed
}
