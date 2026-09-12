import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import '../../../backend/providers/app_providers.dart';
import '../../../backend/models/category.dart';
import '../../core_ui/theme/app_theme.dart';
import '../../core_ui/widgets/zen_buttons.dart';
import '../../core_ui/widgets/soft_text_field.dart';
import '../../core_ui/utils/app_toast.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isSyncing = false;
  bool _isLoggedIn = false;
  String? _userEmail;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final driveService = ref.read(driveBackupServiceProvider);
    final user = await driveService.currentUser;
    if (user != null) {
      setState(() {
        _isLoggedIn = true;
        _userEmail = user.email;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.only(
          top: 20,
          bottom: 120,
          left: 24,
          right: 24,
        ),
        children: [
          // Header
          Text(
            "Hồ Sơ Của Bạn 🌸",
            style: Theme.of(
              context,
            ).textTheme.displayLarge?.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 8),
          Text(
            "Lưu giữ những hương vị không bao giờ phai...",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.pebble,
              fontStyle: FontStyle.italic,
            ),
          ),

          const SizedBox(height: 35),

          // Cloud Sync Section
          _buildSectionTitle("Đồng Bộ Đám Mây ☁️"),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(32),
                topRight: Radius.circular(14),
                bottomRight: Radius.circular(30),
                bottomLeft: Radius.circular(16),
              ),
              border: Border.all(color: AppTheme.oak.withValues(alpha: 0.14)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: const BoxDecoration(
                        color: AppTheme.surfaceSoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Symbols.cloud_done,
                        color: AppTheme.matchaDeep,
                        size: 28,
                        fill: 1,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isLoggedIn
                                ? "Google Drive Đã Kết Nối"
                                : "Chưa kết nối Google Drive",
                            style: const TextStyle(
                              color: AppTheme.oak,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isLoggedIn
                                ? (_userEmail ?? "Đã liên kết")
                                : "Liên kết để sao lưu dữ liệu an toàn",
                            style: const TextStyle(
                              color: AppTheme.pebble,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                if (!_isLoggedIn)
                  BtnPrimaryZen(
                    text: "Liên Kết Tài Khoản Google",
                    onPressed: () async {
                      final driveService = ref.read(driveBackupServiceProvider);
                      final user = await driveService.signIn();
                      if (!context.mounted) return;
                      if (user != null) {
                        setState(() {
                          _isLoggedIn = true;
                          _userEmail = user.email;
                        });
                      } else {
                        AppToast.show(
                          context,
                          "Đăng nhập thất bại hoặc bị hủy.",
                          isError: true,
                        );
                      }
                    },
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _handleBackup,
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: AppTheme.matchaSoft.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppTheme.matchaSoft),
                            ),
                            alignment: Alignment.center,
                            child: _isSyncing
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppTheme.matchaDeep,
                                    ),
                                  )
                                : const Text(
                                    "Tải Lên (Backup)",
                                    style: TextStyle(
                                      color: AppTheme.matchaDeep,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: BtnOutlineZen(
                          text: "Khôi Phục",
                          onPressed: _handleRestore,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          const SizedBox(height: 35),

          // Categories Management Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSectionTitle("Quản Lý Phân Loại 🏷️"),
              GestureDetector(
                onTap: _showAddCategoryDialog,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.terracottaSoft.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Symbols.add,
                        color: AppTheme.terracottaDeep,
                        size: 18,
                      ),
                      SizedBox(width: 4),
                      Text(
                        "Thêm",
                        style: TextStyle(
                          color: AppTheme.terracottaDeep,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          ...categories.map((cat) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.oak.withValues(alpha: 0.14),
                  ),
                ),
                child: Row(
                  children: [
                    Text(cat.icon, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Text(
                        cat.name,
                        style: const TextStyle(
                          color: AppTheme.oak,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (!cat.isFixed)
                      GestureDetector(
                        onTap: () {
                          ref
                              .read(categoriesProvider.notifier)
                              .removeCategory(cat.id);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: AppTheme.dangerSoft,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Symbols.close,
                            color: AppTheme.danger,
                            size: 16,
                          ),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.pebbleLightest,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          "Mặc định",
                          style: TextStyle(
                            color: AppTheme.pebble,
                            fontSize: 11,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppTheme.oak,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Future<void> _handleBackup() async {
    setState(() {
      _isSyncing = true;
    });

    final driveService = ref.read(driveBackupServiceProvider);
    final error = await driveService.backupData();

    if (!mounted) return;
    setState(() {
      _isSyncing = false;
    });

    if (error == null) {
      AppToast.show(context, "Đã sao lưu lên Google Drive ☁️", isError: false);
    } else {
      AppToast.show(context, error, isError: true);
    }
  }

  void _handleRestore() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Text(
          "Xác nhận Khôi Phục",
          style: TextStyle(color: AppTheme.oak),
        ),
        content: const Text(
          "Dữ liệu hiện tại trên máy sẽ bị XÓA TOÀN BỘ và thay thế bằng dữ liệu từ Google Drive. Bạn có chắc chắn không?",
          style: TextStyle(color: AppTheme.ink),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Hủy", style: TextStyle(color: AppTheme.pebble)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              setState(() => _isSyncing = true);
              final driveService = ref.read(driveBackupServiceProvider);
              final error = await driveService.restoreData();

              if (!mounted) return;
              setState(() => _isSyncing = false);

              if (error == null) {
                ref.read(categoriesProvider.notifier).loadCategories();
                ref.read(recipesProvider.notifier).loadRecipes();
                if (!mounted) return;
                AppToast.show(context, "Đã khôi phục dữ liệu từ đám mây!");
              } else {
                if (!mounted) return;
                AppToast.show(context, error, isError: true);
              }
            },
            child: const Text(
              "Khôi Phục",
              style: TextStyle(
                color: AppTheme.danger,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddCategoryDialog() {
    String emoji = "🍲";
    String name = "";

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Dialog(
            backgroundColor: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(14),
                  bottomRight: Radius.circular(30),
                  bottomLeft: Radius.circular(16),
                ),
                border: Border.all(color: AppTheme.oak.withValues(alpha: 0.14)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Thêm Phân Loại Mới ✨",
                    style: TextStyle(
                      color: AppTheme.oak,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 25),

                  const Text(
                    "Biểu tượng (Emoji)",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SoftTextField(
                    hint: "VD: 🍰, 🍔, 🥗",
                    onChanged: (val) {
                      emoji = val.isNotEmpty ? val : "🍲";
                    },
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    "Tên phân loại",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SoftTextField(
                    hint: "VD: Đồ chay, Bữa sáng...",
                    onChanged: (val) {
                      name = val;
                    },
                  ),

                  const SizedBox(height: 30),

                  BtnPrimaryZen(
                    text: "Lưu Phân Loại",
                    onPressed: () {
                      if (name.isNotEmpty) {
                        final newCategory = Category()
                          ..name = name
                          ..icon = emoji
                          ..isFixed = false;

                        ref
                            .read(categoriesProvider.notifier)
                            .addCategory(newCategory);
                        Navigator.pop(context);
                      }
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
