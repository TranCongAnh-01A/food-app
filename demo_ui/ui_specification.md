Chào bạn, tôi đã lọc bỏ toàn bộ các thông tin về thị giác (màu sắc, font chữ, kích thước pixel, hiệu ứng glassmorphism, animation chi tiết...) và chỉ giữ lại **Cấu trúc Layout, Các thành phần chức năng (Components), Luồng điều hướng (Navigation) và Văn bản UX (Copywriting)**.

Tài liệu dưới đây đóng vai trò là một **Wireframe/Functional Spec**, giúp AI hoặc Designer khác tự do sáng tạo Design System (màu sắc, typography, shape) riêng của họ mà không bị gò bó, nhưng vẫn đảm bảo app có đầy đủ tính năng và luồng đi logic.

---

# 📱 SPECIFICATION CHỨC NĂNG & CẤU TRÚC — HƯƠNG VỊ APP

**Mục đích:** Tài liệu mô tả cấu trúc layout, các thành phần UI cần có và luồng tương tác của ứng dụng "Hương Vị App". Dùng làm nền tảng để Designer/AI tự do sáng tạo Visual & Design System.

## Thông Tin Chung Về Luồng & Trạng Thái (UX Patterns)

* **Toast Notification:** Cần có thông báo trượt từ trên xuống cho các hành động Thành công (Success) hoặc Lỗi (Error), tự động ẩn sau 3 giây.
* **Empty State:** Các màn hình danh sách cần có trạng thái trống (kèm icon minh họa và text hướng dẫn hành động).
* **Loading State:** Các nút hành động (Lưu, Đồng bộ...) cần có trạng thái loading khi đang xử lý.

---

## TRANG 1: Trang Chủ (HomeScreen)

**Layout tổng thể:** Màn hình cuộn dọc, có Bottom Navigation Bar cố định ở dưới.

**Các thành phần UI (từ trên xuống):**

1. **Header:**
    * Text tiêu đề: "Lưu giữ hương vị..."
    * Text chào hỏi dynamique: "Chào buổi sáng, Nàng Thơ 🌸" (Có thể thay đổi theo buổi).
2. **Search Bar:**
    * Ô tìm kiếm với placeholder: "Tìm công thức yêu thích..."
    * *Chức năng:* Lọc real-time danh sách recipe theo tên khi gõ.
3. **Category Filter:**
    * Danh sách chip cuộn ngang.
    * Chip mặc định: ✨ "Tất cả".
    * Các chip động lấy từ database.
    * *Trạng thái:* Phân biệt rõ chip "Đang chọn" và "Chưa chọn".
    * *Chức năng:* Lọc danh sách recipe theo category.
4. **Section Title:** "Công thức yêu thích"
5. **Recipe Cards List:**
    * *Empty State:* Icon + Text "Chưa có công thức nào. Hãy thêm món mới nhé! 🍳"
    * *Recipe Card (Mỗi item gồm):*
        * Ảnh đại diện món ăn (Nếu lỗi/không có ảnh: hiển thị trạng thái broken image).
        * Badge Đánh dấu yêu thích (Bookmark) ở góc ảnh.
        * Tên món ăn.
        * Info row: Tên category | Sao đánh giá (Rating) | Độ khó (Difficulty).
    * *Tương tác:* Tap vào card -> Chuyển sang Trang Chi Tiết.

---

## TRANG 2: Gacha Món Ăn (RandomizerScreen)

**Layout tổng thể:** Tập trung vào một khu vực hiển thị lá bài ở giữa màn hình.

**Các thành phần UI:**

1. **Header & Subtitle:**
    * Title: "Gacha Món Ăn"
    * Subtitle: "Chạm để vũ trụ mách bảo bạn hôm nay ăn gì 🌙"
2. **Category Filter:**
    * Tương tự trang chủ (Lọc theo phân loại trước khi rút thăm).
3. **Tarot Card Stage (Khu vực lá bài):**
    * *Trạng thái chưa lật:* Hiển thị mặt sau lá bài. Có hiệu ứng chờ (idle animation). Text gợi ý: "✦ Chạm vào lá bài ✦".
    * *Animation Sequence khi chạm:* Rung lắc -> Phát hiệu ứng triệu hồi -> Lật bài 3D -> Hiển thị kết quả.
    * *Trạng thái đã lật (Mặt trước):*
        * Hiển thị ảnh món ăn.
        * Badge Category.
        * Tên recipe.
        * Info: Độ khó + Rating.
        * Text trạng thái: "🌸 Vũ trụ đã chọn cho bạn"
4. **Action Buttons (Hiện ra sau khi lật bài):**
    * Nút 1: "Rút lá khác" (Reset lại trạng thái mặt sau).
    * Nút 2: "Xem công thức" (Điều hướng đến Trang Chi Tiết).
    * *Lưu ý:* Nếu người dùng đổi Category Filter khi đang xem kết quả -> Tự động reset và rút lá khác.

---

## TRANG 3: Thêm/Sửa Công Thức (AddRecipeScreen)

**Layout tổng thể:** Form nhập liệu cuộn dọc, có nút Back ở góc trái trên.

**Các thành phần UI:**

1. **Header:** Nút Back | Title "Thêm Công Thức" hoặc "Sửa Công Thức".
2. **Upload Area (Chọn ảnh):**
    * *Trạng thái trống:* Khu vực chạm để mở Dialog chọn nguồn (Camera / Gallery). Có icon và text "Tải ảnh món ăn lên".
    * *Trạng thái đã có ảnh:* Hiển thị ảnh xem trước.
3. **Form Fields:**
    * **Tên món ăn 🍲:** TextField 1 dòng. Placeholder: "VD: Trứng rán bóng đêm..."
    * **Nguyên liệu 🥬:** TextField nhiều dòng. *Tự động động:* Thêm dấu gạch đầu dòng "• " khi xuống dòng.
    * **Cách chế biến 🍳:** TextField nhiều dòng. *Tự động:* Thêm số thứ tự "1. ", "2. "... khi xuống dòng.
    * **Phân loại ✦:** Hiển thị danh sách chip category (Wrap layout). Cho phép chọn nhiều chip (Multi-select).
4. **Nút Lưu:**
    * Text: "✨ Lưu Công Thức ✨" hoặc "✨ Cập Nhật Công Thức ✨".
    * *Validate:* Bắt buộc phải có Tên + Ảnh.
    * *Thành công:* Báo Toast và Pop về trang trước.

---

## TRANG 4: Chi Tiết Công Thức (RecipeDetailScreen)

**Layout tổng thể:** Cấu trúc Collapsing Header (Ảnh đại diện thu nhỏ lại khi cuộn xuống).

**Các thành phần UI:**

1. **Hero Image (Header có thể thu gọn):**
    * Ảnh món ăn kích thước lớn.
    * Nút Back (Quay lại).
    * Nút Edit (Sửa - Chuyển đến Trang 3 ở mode Sửa).
    * Nút Delete (Xóa - Mở Dialog xác nhận).
2. **Content Card (Thông tin chi tiết):**
    * **Tên món ăn.**
    * **Stats Row:** Độ khó | Đánh giá (Sao) | Số lần đã nấu.
    * **Section Nguyên liệu:** List dạng gạch đầu dòng.
    * **Section Cách chế biến:** List dạng đánh số thứ tự (Step-by-step).
    * **Section Ghi chú rút kinh nghiệm:** Khung hiển thị text ghi chú của người dùng.
    * **Nút Action:** "Xác nhận đã nấu xong 🍳" -> Mở Bottom Sheet Đánh Giá.
3. **Bottom Sheet Đánh Giá (Modal):**
    * Title: "Đánh Giá Món Ăn 🧑‍🍳"
    * **Rating Stars:** 5 sao để chạm chọn.
    * **Difficulty Selection:** 3 Chip (🌱 Dễ | ⚡ Trung bình | 🔥 Khó).
    * **Notes:** TextField "Ghi chú rút kinh nghiệm (Tùy chọn)".
    * Nút "Hoàn tất 🍳" (Lưu đánh giá, tăng số lần nấu, đóng sheet).
4. **Dialog Xóa:**
    * Cảnh báo hành động không thể hoàn tác. Nút "Hủy" và "Xóa".

---

## TRANG 5: Hồ Sơ (ProfileScreen)

**Layout tổng thể:** Màn hình cài đặt, cuộn dọc.

**Các thành phần UI:**

1. **Header:** "Hồ Sơ Của Bạn 🌸" và Subtitle.
2. **Section: Đồng Bộ Đám Mây ☁️:**
    * *Trạng thái chưa login:* Text báo chưa kết nối + Nút "Liên Kết Tài Khoản Google".
    * *Trạng thái đã login:* Hiển thị email + 2 Nút: "Tải Lên (Backup)" và "Khôi Phục (Restore)".
    * *Dialog Xác Nhận Khôi Phục:* Cảnh báo dữ liệu máy sẽ bị xóa đè.
3. **Section: Quản Lý Phân Loại 🏷️:**
    * Danh sách categories hiện có.
    * Phân biệt Category "Mặc định" (không thể xóa) và Category "Tùy chỉnh" (có nút ❌ để xóa).
    * Nút "Thêm" phân loại mới.
4. **Dialog Thêm Phân Loại Mới:**
    * Field 1: Nhập Biểu tượng (Emoji).
    * Field 2: Nhập Tên phân loại.
    * Nút "Lưu Phân Loại".

---

## TRANG 6: Yêu Thích (Placeholder)

* **Layout:** Màn hình trống, căn giữa.
* **Text:** "Yêu thích (Sắp ra mắt)"

---

## BOTTOM NAVIGATION BAR

**Vị trí:** Cố định dưới cùng của 4 Tab chính (Trang chủ, Ngẫu nhiên, Yêu thích, Hồ sơ).

**Cấu trúc 5 điểm chạm:**

1. **Tab 1:** 🏠 Trang chủ
2. **Tab 2:** 🎲 Ngẫu nhiên
3. **Điểm nhấn trung tâm (Floating Action Button):** Nút ➕ (Kích thước lớn hơn, nổi lên trên để thu hút sự chú ý). *Hành vi:* Push overlay đến Trang Thêm Công Thức (không replace tab hiện tại).
4. **Tab 4:** ❤️ Yêu thích
5. **Tab 5:** 👤 Hồ sơ

**Trạng thái:** Phân biệt rõ icon "Đang active" và "Inactive". Chuyển đổi tab cần có transition animation mượt mà.
