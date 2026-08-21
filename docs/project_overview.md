# 📋 TỔNG QUAN DỰ ÁN — HƯƠNG VỊ APP

> **Tài liệu tự động tạo bởi AI** — Ngày: 2026-07-31
> Phiên bản app: `1.0.0+1`

---

## 1. Thông Tin Chung

| Thuộc tính | Giá trị |
|---|---|
| **Tên ứng dụng** | Hương Vị App |
| **Framework** | Flutter (Dart SDK ^3.11.4) |
| **Nền tảng** | Android (chưa có cấu hình iOS) |
| **Loại ứng dụng** | Ứng dụng lưu trữ & quản lý công thức nấu ăn cá nhân |
| **Cơ sở dữ liệu** | Isar (NoSQL local database) |
| **State Management** | Riverpod (StateNotifier) |
| **Sao lưu đám mây** | Google Drive AppData (ZIP backup) |
| **Design System** | Glassmorphism + Pastel Pink + Google Fonts (Lora + Nunito) |

---

## 2. Kiến Trúc Dự Án

```
lib/
├── main.dart                          # Entry point — ProviderScope → MaterialApp → MainScreen
├── frontend/
│   ├── core_ui/
│   │   ├── theme/
│   │   │   └── app_theme.dart         # Color palette, Typography (Lora, Nunito)
│   │   ├── widgets/
│   │   │   ├── app_background.dart    # Animated gradient background (blob painter)
│   │   │   ├── custom_bottom_nav.dart # Bottom navigation bar (4 tabs + center add button)
│   │   │   ├── glass_container.dart   # Glassmorphism container (BackdropFilter + blur)
│   │   │   ├── glass_fallback_image.dart  # Fallback khi ảnh lỗi
│   │   │   ├── glass_skeleton_loader.dart # Skeleton loading animation
│   │   │   ├── glow_button.dart       # Nút gradient có hiệu ứng scale khi nhấn
│   │   │   ├── magic_effects.dart     # Hiệu ứng Gacha: shake, sparkles, petals, shine, glow
│   │   │   ├── recipe_card.dart       # [KHÔNG SỬ DỤNG] — Card cho recipe
│   │   │   ├── recipe_image_widget.dart   # [KHÔNG SỬ DỤNG] — CachedNetworkImage widget
│   │   │   └── soft_text_field.dart   # TextField có hiệu ứng glow khi focus
│   │   └── utils/
│   │       └── app_toast.dart         # Custom overlay toast notification
│   ├── models/
│   │   └── recipe_image.dart          # [KHÔNG SỬ DỤNG] — Abstract class RecipeImage + UnsplashImage
│   └── screens/
│       ├── main_screen.dart           # Shell screen: PageView + Bottom Navigation
│       ├── home/
│       │   └── home_screen.dart       # Trang chủ: search, category filter, recipe list
│       ├── randomizer/
│       │   └── randomizer_screen.dart # Gacha món ăn: lá bài tarot lật ngẫu nhiên
│       ├── add_recipe/
│       │   └── add_recipe_screen.dart # Form thêm/sửa công thức
│       ├── recipe_detail/
│       │   └── recipe_detail_screen.dart # Chi tiết công thức + đánh giá + xóa
│       └── profile/
│           └── profile_screen.dart    # Hồ sơ: Google Drive sync + quản lý category
└── backend/
    ├── models/
    │   ├── category.dart              # Isar model: id, name, icon (emoji), isFixed
    │   ├── category.g.dart            # Generated Isar code
    │   ├── recipe.dart                # Isar model: id, name, categoryId, imagePath, rating, cookCount, difficulty, notes, ingredients[], instructions[]
    │   └── recipe.g.dart              # Generated Isar code
    ├── providers/
    │   └── app_providers.dart         # Riverpod providers: IsarService, ImageService, DriveBackupService, CategoriesNotifier, RecipesNotifier
    └── services/
        ├── isar_service.dart          # CRUD cho Category & Recipe, seed data mặc định
        ├── drive_backup_service.dart  # Google Sign-In, backup/restore ZIP lên Drive AppData
        └── image_service.dart         # Chọn ảnh (camera/gallery), crop, lưu vào local storage
```

---

## 3. Tech Stack & Dependencies

### Production Dependencies

| Package | Version | Mục đích |
|---|---|---|
| `flutter` | SDK | Framework chính |
| `flutter_riverpod` | ^2.6.1 | State management (StateNotifier pattern) |
| `isar` | ^3.1.0+1 | NoSQL local database |
| `isar_flutter_libs` | ^3.1.0+1 | Isar native binaries |
| `google_fonts` | ^8.2.0 | Typography: Lora (heading), Nunito (body) |
| `cached_network_image` | ^3.4.1 | Cache ảnh từ network (hiện KHÔNG sử dụng) |
| `image_picker` | ^1.2.3 | Chọn ảnh từ camera/gallery |
| `image_cropper` | ^12.2.1 | Crop ảnh trước khi lưu |
| `path_provider` | ^2.1.6 | Lấy đường dẫn thư mục ứng dụng |
| `google_sign_in` | ^6.2.1 | Đăng nhập Google |
| `googleapis` | ^16.0.0 | Google Drive API |
| `googleapis_auth` | ^2.3.3 | Xác thực Google API |
| `archive` | ^4.0.9 | Nén/giải nén ZIP cho backup |
| `cupertino_icons` | ^1.0.8 | Icon iOS style |

### Dev Dependencies

| Package | Version | Mục đích |
|---|---|---|
| `flutter_lints` | ^6.0.0 | Lint rules |
| `build_runner` | ^2.4.13 | Code generation (Isar) |
| `isar_generator` | ^3.1.0+1 | Isar schema generator |

---

## 4. Data Models

### Category (Isar Collection)

| Field | Type | Mô tả |
|---|---|---|
| `id` | `Id` (auto increment) | Primary key |
| `name` | `String` | Tên phân loại (VD: "Nước uống", "Đồ ngọt") |
| `icon` | `String` | Emoji icon (VD: "🍹", "🧁") |
| `isFixed` | `bool` | `true` = mặc định (Nước uống, Đồ ngọt, Đồ mặn), không cho xóa |

**Seed Data mặc định**: 🍹 Nước uống, 🧁 Đồ ngọt, 🍲 Đồ mặn

### Recipe (Isar Collection)

| Field | Type | Mô tả |
|---|---|---|
| `id` | `Id` (auto increment) | Primary key |
| `name` | `String` | Tên món ăn |
| `categoryId` | `int` | FK → Category.id |
| `imagePath` | `String` | Đường dẫn ảnh local (food_images/) |
| `rating` | `int` | Đánh giá 0-5 sao (0 = chưa đánh giá) |
| `cookCount` | `int` | Số lần đã nấu |
| `difficulty` | `String` | "Chưa rõ", "🌱 Dễ", "⚡ Trung bình", "🔥 Khó" |
| `notes` | `String` | Ghi chú rút kinh nghiệm |
| `ingredients` | `List<String>` | Danh sách nguyên liệu |
| `instructions` | `List<String>` | Các bước thực hiện |

---

## 5. Backend Services

### IsarService
- CRUD đầy đủ cho `Category` và `Recipe`
- Auto-seed 3 categories mặc định khi DB trống
- Khi xóa category: chuyển tất cả recipes thuộc category đó sang category mặc định đầu tiên
- `reviewRecipe()`: cập nhật rating + difficulty + notes + tăng cookCount

### DriveBackupService
- Đăng nhập Google (scope: `driveAppdataScope`)
- **Backup**: Nén file Isar DB + thư mục `food_images/` → ZIP → Upload lên Drive AppData
- **Restore**: Tải ZIP từ Drive → Giải nén đè lên local
- Auto-backup khi app chuyển sang trạng thái `paused` (lifecycle observer trong MainScreen)

### ImageService
- Hiển thị dialog chọn nguồn ảnh (Camera / Gallery)
- Crop ảnh với `ImageCropper` (không khóa tỷ lệ)
- Lưu ảnh vào `{appDocDir}/food_images/recipe_{timestamp}.jpg`

---

## 6. Danh Sách Màn Hình

### 6.1. MainScreen (Shell)
- Bottom navigation bar: 4 tab (🏠 Trang chủ, 🎲 Ngẫu nhiên, ❤️ Yêu thích, 👤 Hồ sơ) + nút ➕ ở giữa
- `AnimatedSwitcher` chuyển đổi giữa các tab
- Nút ➕ mở màn hình `AddRecipeScreen` (push navigation)
- Lifecycle observer: auto-backup khi app pause

### 6.2. HomeScreen (Trang chủ)
- Header: "Lưu giữ hương vị..." + greeting "Chào buổi sáng, Nàng Thơ 🌸"
- Search bar: lọc recipe theo tên
- Category filter: chip ngang, "Tất cả" + các category từ DB
- Recipe list: card với ảnh, tên, category, rating, difficulty
- Tap card → RecipeDetailScreen

### 6.3. RandomizerScreen (Gacha Món Ăn)
- Category filter giống HomeScreen
- Lá bài tarot: mặt sau (ảnh sakura), mặt trước (recipe info)
- Animation sequence: Shake → Flip → Shine → Falling Petals
- Sau khi lật: 2 nút "Rút lá khác" + "Xem công thức"

### 6.4. AddRecipeScreen (Thêm/Sửa Công Thức)
- Có thể dùng cho cả thêm mới và sửa (nhận `recipeToEdit`)
- Upload ảnh (tap vùng upload)
- Form fields: Tên món ăn, Nguyên liệu (auto bullet •), Cách chế biến (auto numbering 1. 2. 3.)
- Chọn category (Wrap chips)
- Nút lưu gradient (pink → orange)

### 6.5. RecipeDetailScreen (Chi Tiết Công Thức)
- Hero image (SliverAppBar, collapsible)
- Nút: ← Back, ✏️ Edit, 🗑️ Delete
- Thông tin: Độ khó, Đánh giá, Số lần nấu
- Nguyên liệu (bullet list) + Cách chế biến (numbered list)
- Ghi chú rút kinh nghiệm (nếu có)
- Nút "Xác nhận đã nấu xong 🍳" → Bottom sheet đánh giá:
  - Rating 1-5 sao
  - Chọn độ khó: Dễ / Trung bình / Khó
  - Ghi chú
  - Nút "Hoàn tất 🍳"

### 6.6. ProfileScreen (Hồ Sơ)
- Header: "Hồ Sơ Của Bạn 🌸"
- Cloud Sync section:
  - Chưa đăng nhập → Nút "Liên Kết Tài Khoản Google"
  - Đã đăng nhập → 2 nút: "Tải Lên (Backup)" + "Khôi Phục (Restore)"
  - Restore có dialog xác nhận
- Quản Lý Phân Loại:
  - Danh sách category (icon + tên)
  - Nút ❌ xóa cho category tùy chỉnh
  - Label "Mặc định" cho category cố định
  - Nút "Thêm" → Dialog: nhập emoji + tên

---

## 7. Design System

### Color Palette

| Token | Hex | Dùng cho |
|---|---|---|
| `bgGradientStart` | `#FFE6FA` | Background gradient start |
| `bgGradientEnd` | `#FFF0F5` | Background gradient end |
| `accent` | `#FF7EB3` | Nút, icon, highlight |
| `accentLight` | `#FFB6D3` | Hover, soft highlight |
| `headingColor` | `#5C3A4D` | Tiêu đề, text chính |
| `bodyColor` | `#856A77` | Text phụ, mô tả |
| `leafGreen` | `#8BC6A8` | Accent phụ (chưa dùng nhiều) |

### Typography

| Style | Font | Weight | Dùng cho |
|---|---|---|---|
| `displayLarge` | Lora (italic) | Bold | Tiêu đề chính |
| `displayMedium` | Lora | Semi-bold | Tiêu đề phụ |
| `titleLarge` | Lora | Bold | Section title |
| `bodyLarge` | Nunito (16px) | Regular | Text chính |
| `bodyMedium` | Nunito (14px) | Regular | Text phụ |

### UI Components

| Widget | Mô tả |
|---|---|
| `GlassContainer` | Container glassmorphism: BackdropFilter blur(15), nền trắng 40% opacity, viền trắng 60% |
| `GlowButton` | Nút gradient (pink → cam) có shadow glow + scale animation khi tap |
| `SoftTextField` | TextField có hiệu ứng glow border khi focus |
| `AppBackground` | Background animated: gradient + 3 blob circles di chuyển chậm |
| `CustomBottomNav` | Bottom bar glassmorphism: 4 icon + nút tròn gradient ở giữa |
| `AppToast` | Toast notification overlay: slide down + fade, auto dismiss 3s |

---

## 8. Assets

```
assets/
└── images/
    └── card_sakura.jpg   # Mặt sau lá bài tarot (1.6 MB)
```

---

## 9. Lỗi & Vấn Đề Phát Hiện

### 🔴 Critical

#### 9.1. Biến `media` thừa trong DriveBackupService
- **File**: `lib/backend/services/drive_backup_service.dart` (dòng 128-136)
- **Mô tả**: Trong hàm `restoreData()`, dòng 128-131 gọi `driveApi.files.get()` với `DownloadOptions.metadata` gán vào biến `media`, nhưng biến này **không bao giờ được sử dụng**. Ngay sau đó, dòng 133-136 lại gọi `driveApi.files.get()` lần nữa với `DownloadOptions.fullMedia`. Điều này gây ra một API request thừa mỗi lần restore.
- **Gợi ý sửa**: Xóa dòng 128-131 (biến `media`).

### 🟡 Medium

#### 9.2. Không dùng ListView.builder cho danh sách Recipe
- **File**: `lib/frontend/screens/home/home_screen.dart` (dòng 176-178)
- **Mô tả**: Dùng `Column + filteredRecipes.map().toList()` để render danh sách recipe. Khi danh sách lớn, toàn bộ widget sẽ được build cùng lúc thay vì lazy-loaded, gây lãng phí bộ nhớ và giảm performance.
- **Gợi ý sửa**: Chuyển sang `SliverList` với `SliverChildBuilderDelegate` hoặc tách riêng thành `ListView.builder`.

#### 9.3. Tab "Yêu thích" chưa triển khai
- **File**: `lib/frontend/screens/main_screen.dart` (dòng 43)
- **Mô tả**: Tab index 2 ("Yêu thích") chỉ là placeholder `Center(child: Text("Yêu thích (Sắp ra mắt)"))`. Chức năng chưa được triển khai nhưng nút tab vẫn có thể nhấn.
- **Gợi ý**: Triển khai chức năng hoặc disable tab, hiện thông báo "Coming soon" rõ ràng hơn.

#### 9.4. Dead Code — RecipeImage model & RecipeImageWidget
- **Files**: 
  - `lib/frontend/models/recipe_image.dart`
  - `lib/frontend/core_ui/widgets/recipe_image_widget.dart`
  - `lib/frontend/core_ui/widgets/glass_fallback_image.dart`
  - `lib/frontend/core_ui/widgets/glass_skeleton_loader.dart`
  - `lib/frontend/core_ui/widgets/recipe_card.dart`
- **Mô tả**: Các file trên định nghĩa model `RecipeImage`, `UnsplashImage`, widget `RecipeImageWidget` (dùng `CachedNetworkImage`), `GlassFallbackImage`, `GlassSkeletonLoader`, và `RecipeCard` nhưng **không được import hay sử dụng ở bất kỳ screen nào**. Đây là dead code, có thể là từ một phiên bản thiết kế cũ khi app dùng ảnh online thay vì ảnh local.
- **Gợi ý sửa**: Xóa các file không sử dụng hoặc tích hợp nếu có kế hoạch dùng ảnh online trong tương lai.

#### 9.5. I/O đồng bộ trong build method
- **File**: `lib/frontend/screens/home/home_screen.dart` (dòng 206)
- **Mô tả**: `File(recipe.imagePath).existsSync()` là thao tác I/O đồng bộ, được gọi trực tiếp trong `build()` method. Khi danh sách recipe dài, điều này có thể gây jank (frame drop) vì UI thread bị block.
- **Gợi ý sửa**: Cache kết quả `existsSync()` trong state hoặc dùng `FutureBuilder`.

### 🟠 Low

#### 9.6. Private type in public API
- **File**: `lib/frontend/core_ui/widgets/glow_button.dart` (dòng 17)
- **Mô tả**: `_GlowButtonState` là private type nhưng được trả về từ `createState()` — vi phạm lint rule `library_private_types_in_public_api`. Không gây lỗi runtime nhưng là bad practice.
- **Gợi ý sửa**: Dùng `State<GlowButton>` làm return type hoặc tắt lint rule.

#### 9.7. Sử dụng lẫn lộn `withOpacity()` và `withValues(alpha:)`
- **Files**: Nhiều file (home_screen, add_recipe_screen, recipe_detail_screen, profile_screen, glass_container, custom_bottom_nav...)
- **Mô tả**: Một số nơi dùng `Color.withOpacity(0.x)` (deprecated trong Flutter mới), một số nơi dùng `Color.withValues(alpha: 0.x)`. Thiếu nhất quán trong codebase.
- **Gợi ý sửa**: Đồng bộ toàn bộ sang `withValues(alpha:)`.

#### 9.8. Greeting cứng không phản ánh thời gian thực
- **File**: `lib/frontend/screens/home/home_screen.dart` (dòng 49)
- **Mô tả**: Text "Chào buổi sáng, Nàng Thơ 🌸" luôn hiển thị cố định, không thay đổi theo thời gian trong ngày (chiều, tối...).
- **Gợi ý sửa**: Dùng `DateTime.now().hour` để chọn greeting phù hợp (sáng/chiều/tối).

#### 9.9. AnimationController tạo khi `isActive = false`
- **File**: `lib/frontend/core_ui/widgets/app_background.dart` (dòng 21-27)
- **Mô tả**: `AppBackground` luôn tạo `AnimationController` trong `initState()` ngay cả khi `isActive = false` (VD: RecipeDetailScreen truyền `isActive: false`). Controller vẫn tồn tại dù không chạy.
- **Gợi ý sửa**: Chỉ tạo controller khi `isActive = true`, hoặc dùng lazy initialization.

---

## 10. Đề Xuất Cải Thiện Tương Lai

1. **Hoàn thiện tab Yêu thích**: Thêm trường `isFavorite` vào Recipe model, hiển thị danh sách đã đánh dấu yêu thích
2. **Dọn dead code**: Xóa `recipe_image.dart`, `recipe_image_widget.dart`, `glass_fallback_image.dart`, `glass_skeleton_loader.dart`, `recipe_card.dart` nếu không cần
3. **Thêm unit tests**: Thư mục `test/` hiện trống
4. **Dark mode**: Chưa hỗ trợ, hiện chỉ có 1 theme sáng
5. **Xử lý offline**: Không có indicator khi mất mạng, backup sẽ fail im lặng
6. **Tìm kiếm nâng cao**: Search hiện chỉ theo tên, có thể mở rộng theo nguyên liệu
