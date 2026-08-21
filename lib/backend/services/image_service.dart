import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:path_provider/path_provider.dart';
import '../../frontend/core_ui/theme/app_theme.dart';

class ImageService {
  final ImagePicker _picker = ImagePicker();

  /// Hiện Dialog cho phép chọn chụp ảnh mới hoặc lấy từ thư viện
  Future<String?> pickAndCropImage(BuildContext context) async {
    final ImageSource? source = await showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFFFF0F5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Thêm ảnh món ăn 📸",
          style: TextStyle(color: AppTheme.headingColor),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.camera_alt_rounded, color: AppTheme.accent),
              title: const Text("Chụp ảnh mới"),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: Icon(
                Icons.photo_library_rounded,
                color: AppTheme.accent,
              ),
              title: const Text("Chọn từ thư viện"),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return null;

    final XFile? pickedFile = await _picker.pickImage(
      source: source,
      imageQuality: 80,
    );
    if (pickedFile == null) return null;

    // Tiến hành crop ảnh theo tỷ lệ thẻ bài (2:3 hoặc 3:4) dọc
    CroppedFile? croppedFile = await ImageCropper().cropImage(
      sourcePath: pickedFile.path,
      compressQuality: 85,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Căn chỉnh khung ảnh',
          toolbarColor: AppTheme.accent,
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio:
              false, // Bỏ khóa để user có thể cắt ảnh ngang/dọc tuỳ ý
        ),
        IOSUiSettings(
          title: 'Căn chỉnh ảnh',
          aspectRatioLockEnabled: false,
          resetAspectRatioEnabled: true,
        ),
      ],
    );

    if (croppedFile == null) return null;

    // Lưu ảnh vĩnh viễn vào bộ nhớ app
    return await _saveImageToLocalStorage(croppedFile.path);
  }

  Future<String> _saveImageToLocalStorage(String tempPath) async {
    final directory = await getApplicationDocumentsDirectory();
    final String imagesPath = '${directory.path}/food_images';

    // Tạo thư mục nếu chưa có
    final Directory imgDir = Directory(imagesPath);
    if (!await imgDir.exists()) {
      await imgDir.create(recursive: true);
    }

    // Đổi tên ảnh theo timestamp để không bị trùng
    final String fileName =
        'recipe_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final String savedPath = '$imagesPath/$fileName';

    // Copy ảnh từ cache sang bộ nhớ vĩnh viễn
    final File tempFile = File(tempPath);
    await tempFile.copy(savedPath);

    return savedPath;
  }
}
