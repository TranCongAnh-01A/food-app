# 🌿 KẾ HOẠCH NÂNG CẤP & HOÀN THIỆN HƯƠNG VỊ APP (WABI-SABI ZEN)

Tài liệu này định hình lộ trình phát triển dài hạn nhằm biến **Hương Vị App** từ một Sổ tay nấu ăn mang phong cách Wabi-Sabi thành một **Hệ sinh thái Nấu nướng & Trải nghiệm Ẩm thực toàn diện, cá nhân hóa sâu sắc**.

---

## 🗺️ BẢNG CHI TIẾT LỘ TRÌNH PHÁT TRIỂN (ROADMAP TABLE)

| Giai Đoạn | Hạng Mục / Tính Năng | Mô Tả Trải Nghiệm (UI/UX) | Mức Độ Ưu Tiên | Thao Tác Kỹ Thuật Dự Kiến |
| :--- | :--- | :--- | :--- | :--- |
| **Giai đoạn 1**<br>*(Core UX & Lắp Đầy)* | **1. Mở khóa Trang Yêu Thích**<br>*(Favorites Tab)* | Đánh thức nút trang "Sắp ra mắt" thành không gian lưu giữ những công thức "món tủ" được thường xuyên thực hiện. | 🔴 **Siêu cao** | • Thêm thuộc tính `isFavorite` vào model Isar.<br>• Thêm icon trái tim gốm đỏ trên thẻ `CeramicCard`.<br>• Dựng UI trang `FavoritesScreen`. |
| | **2. Giỏ Đi Chợ Thông Minh**<br>*(Smart Grocery List)* | Bấm nút gom nguyên liệu từ 2-3 công thức vào danh sách mua sắm. Khi đi siêu thị gạch tích từng món như danh sách giấy note. | 🔴 **Siêu cao** | • Tạo bảng Isar `GroceryItem` (name, quantity, isBought, recipeId).<br>• Thêm nút "Gom vào danh sách đi chợ" ở `RecipeDetailScreen`. |
| | **3. Lịch Thực Đơn Tuần**<br>*(Weekly Meal Planner)* | Lên thực đơn tráng miệng, trưa, tối cho từng ngày từ Thứ 2 đến CN. Có thể liên kết tính năng Gacha để bốc thăm thực đơn! | 🟡 **Cao** | • Tạo model `MealPlan` (dayOfWeek, mealType, recipeId).<br>• Dựng trang Lịch bằng lưới gốm Wabi-Sabi thô mộc. |
| **Giai đoạn 2**<br>*(Trải Nghiệm Bếp & Cảm Xúc)* | **4. Chế Độ "Bếp Chờ"**<br>*(Chef Step-by-Step Mode)* | Khi bắt đầu nấu, mở màn hình toàn full-screen hiển thị font siêu lớn cho từng bước. Màn hình tự khóa sáng (Wakelock) không bị văng tối tay dính lấm le! | 🟡 **Cao** | • Tích hợp gói `wakelock_plus`.<br>• Trang trợ lý trượt (PageView) từng bước, kèm âm thanh bong boog thiền. |
| | **5. Bộ Đếm Giờ Nấu Thiền**<br>*(Zen Kitchen Timer)* | Ngay tại bước nấu "Hầm 20 phút", hiển thị nút đếm ngược thời gian với thanh chuông khánh chuông đồng báo thức nhẹ nhàng. | 🟢 **Trung bình** | • Sử dụng `Timer` bất đồng bộ âm thanh cảnh báo và thông báo Notification Local. |
| | **6. Bộ Lọc Cảm Xúc & Thẻ**<br>*(Tags & Mood Filters)* | Phân tách hashtag (#ĂnChay, #Dưới15Phút, #SiêuCay) và bộ lọc theo tâm trạng ("Hôm nay trời mưa rét thèm gì?"). | 🟢 **Trung bình** | • Thêm `List<String> tags` vào model.<br>• Tạo cuộn Chip chọn tag mượt mà tại Trang chủ. |
| **Giai đoạn 3**<br>*(Sinh Thái & Hào Quang)* | **7. Thiệp Vàng Chia Sẻ**<br>*(Wabi-Sabi Story Cards)* | Xuất công thức thành tấm ảnh thiếp dọc kiểu giấy nhám có ghim polaroid và font chữ thêu thơ để chia sẻ thẳng lên Story FB / Zalo / IG. | 🟢 **Trung bình** | • Dùng `screenshot` & `share_plus` chụp vẽ canvas ra ảnh thiếp phong cách mộc. |
| | **8. Huy Chương Nấu Khỏi**<br>*(Gamification Badges)* | Mở khóa huy hiệu cá tính qua số lượng món nấu thành công: *"Vua Đổ Trứng"*, *"Bếp Trưởng Đêm Khuya"*, *"Tiên Trà Sữa"*. | ⚪ **Nâng cao** | • Đếm `cookedCount` để mở khóa danh hiệu huy chương gốm sáp trong Hồ Sơ. |
| | **9. Cào Biểu Mẫu Từ Ảnh/Web**<br>*(Smart Recipe Extractor)* | Dán link bài đăng hoặc chụp hình sách nấu ăn, AI tự động bóc tách định lượng và nguyên liệu thành bảng công thức! | ⚪ **Nâng cao** | • Tích hợp Gemini Vision / OCR API xử lý chuỗi thông minh từ file ảnh. |

---

## 🔥 ĐỀ DI CHÂN THIÊN THẦN: 3 HẠNG MỤC NÊN BẮT TAY NGAY (SPRINT 1)

Để ứng dụng bứt phá trọn vẹn sự tinh hoa và lấp đầy khoảng trống hiện tại, chúng ta nên tiến hành ngay **3 mũi nhọn vàng** trong giai đoạn tiếp theo:

1. **Thức tỉnh Trang Yêu Thích ([main_screen.dart](file:///d:/project_me/food-app/lib/frontend/screens/main_screen.dart)):** Hiện tại nút thứ 3 ở menu dưới đáy đang để rãnh *(Sắp ra mắt)*. Thay thế nó bằng trang danh sách các món tủ có đánh dấu trái tim sẽ mang lại trải nghiệm hoàn thiện 100%.
2. **Sổ Đi Chợ (Grocery List):** Người dùng yêu bếp cần nhất việc ghi nhớ phải mua gì ở chợ. Gom nguyên liệu từ các món trong app sang tờ giấy note kiểm sắm (checkbox) là tính năng cốt lõi được săn đón nhất.
3. **Chế độ Bếp (Cooking Mode) kèm Chuông Khánh:** Nâng tầm app lên hàng thủ lĩnh trải nghiệm bằng chế độ hướng dẫn trượt từng bước với màn hình không lụi sáng tay khi tay đang làm bẩn bếp.

---

> *✦ "Mỗi chén canh ấm là một bài thơ mộc mạc, mỗi công thức lưu giữ là một miền ký ức vĩnh cửu." ✦*
