import 'package:isar/isar.dart';

part 'board_item.g.dart';

@collection
class BoardItem {
  Id id = Isar.autoIncrement;

  /// Loại thẻ: "text" (Ghi chú văn bản tự do) hoặc "grocery" (Mục đồ cần mua sắm chợ/siêu thị)
  late String itemType;

  /// Nội dung chi tiết (tự do nhập, tự động xuống dòng không giới hạn)
  late String content;

  /// Trạng thái hoàn tất/đã mua sắm (chỉ có hiệu lực với itemType == "grocery")
  bool isChecked = false;

  /// Mốc thời gian khởi tạo để duy trì vị trí hiển thị chuẩn xác trên Bảng Ghi
  late DateTime createdAt;
}
