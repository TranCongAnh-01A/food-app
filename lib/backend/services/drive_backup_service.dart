import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:archive/archive_io.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'isar_service.dart';

class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(this._headers);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _client.send(request..headers.addAll(_headers));
  }
}

class DriveBackupService {
  final IsarService _isarService;

  DriveBackupService(this._isarService);

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [drive.DriveApi.driveAppdataScope],
  );

  /// Trả về user nếu đăng nhập thành công
  Future<GoogleSignInAccount?> signIn() async {
    try {
      final account = await _googleSignIn.signIn();
      return account;
    } catch (e) {
      debugPrint("Lỗi đăng nhập Google: $e");
      return null;
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
  }
  
  Future<GoogleSignInAccount?> get currentUser async => _googleSignIn.currentUser ?? await _googleSignIn.signInSilently();

  Future<drive.DriveApi?> _getDriveApi() async {
    final account = await currentUser;
    if (account == null) return null;
    
    final headers = await account.authHeaders;
    final client = GoogleAuthClient(headers);
    return drive.DriveApi(client);
  }

  /// Nén toàn bộ Isar DB và thư mục ảnh (food_images) thành file ZIP 
  /// Sau đó upload lên thư mục ẩn AppData của Google Drive
  Future<String?> backupData() async {
    try {
      final driveApi = await _getDriveApi();
      if (driveApi == null) return "Lỗi: Không thể xác thực Google. Hãy kiểm tra lại cấu hình SHA-1.";

      final dir = await getApplicationDocumentsDirectory();
      
      // Đường dẫn file zip tạm
      final zipPath = '${dir.path}/foodapp_backup.zip';
      final encoder = ZipFileEncoder();
      encoder.create(zipPath);
      
      // 1. Nén file isar database một cách an toàn
      final safeDbPath = '${dir.path}/default_backup.isar';
      await _isarService.exportDB(safeDbPath);
      final safeDbFile = File(safeDbPath);
      if (await safeDbFile.exists()) {
        // Đổi tên trong file zip thành default.isar để lúc khôi phục đúng tên
        await encoder.addFile(safeDbFile, 'default.isar');
      }
      
      // 2. Nén toàn bộ ảnh trong food_images
      final imgDir = Directory('${dir.path}/food_images');
      if (await imgDir.exists()) {
        await encoder.addDirectory(imgDir);
      }
      
      encoder.close();
      
      // Xóa file db tạm sau khi đã nén vào zip
      if (await safeDbFile.exists()) {
        await safeDbFile.delete();
      }
      
      final zipFile = File(zipPath);
      if (!await zipFile.exists()) return "Lỗi: Không tạo được file ZIP";

      // Xóa file backup cũ trên Drive nếu có
      final fileList = await driveApi.files.list(
        spaces: 'appDataFolder',
        q: "name = 'foodapp_backup.zip'",
      );
      if (fileList.files != null && fileList.files!.isNotEmpty) {
        for (var f in fileList.files!) {
          await driveApi.files.delete(f.id!);
        }
      }

      // Upload file zip mới
      final media = drive.Media(zipFile.openRead(), zipFile.lengthSync());
      final driveFile = drive.File()
        ..name = 'foodapp_backup.zip'
        ..parents = ['appDataFolder'];
        
      await driveApi.files.create(driveFile, uploadMedia: media);
      
      // Xóa file zip tạm ở local
      await zipFile.delete();
      return null; // null nghĩa là thành công
    } catch (e) {
      debugPrint("Lỗi backup: $e");
      return "Lỗi API: $e";
    }
  }

  /// Tải file ZIP từ Google Drive AppData
  /// Xóa toàn bộ dữ liệu hiện tại, giải nén ZIP đè vào
  Future<String?> restoreData() async {
    try {
      final driveApi = await _getDriveApi();
      if (driveApi == null) return "Lỗi: Không thể xác thực Google.";

      // Tìm file backup trên Drive
      final fileList = await driveApi.files.list(
        spaces: 'appDataFolder',
        q: "name = 'foodapp_backup.zip'",
      );
      
      if (fileList.files == null || fileList.files!.isEmpty) {
        return "Lỗi: Không tìm thấy file backup nào trên Drive."; // Không có dữ liệu backup
      }

      final fileId = fileList.files!.first.id!;
      // Sửa lại cách tải file: DownloadOptions.fullMedia
      final drive.Media fullMedia = await driveApi.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia
      ) as drive.Media;

      final dir = await getApplicationDocumentsDirectory();
      final zipPath = '${dir.path}/foodapp_restore.zip';
      final saveFile = File(zipPath);
      
      // Ghi byte ra file
      List<int> dataStore = [];
      await fullMedia.stream.forEach((element) {
        dataStore.addAll(element);
      });
      await saveFile.writeAsBytes(dataStore);

      // Giải nén đè lên bộ nhớ hiện tại (đóng database trước khi ghi đè để tránh FileSystemException)
      await _isarService.closeAndReopenDB(() {
        extractFileToDisk(zipPath, dir.path);
      });
      
      // Dọn file zip tạm
      await saveFile.delete();
      
      return null; // null nghĩa là thành công
    } catch (e) {
      debugPrint("Lỗi khôi phục: $e");
      return "Lỗi API: $e";
    }
  }
}
