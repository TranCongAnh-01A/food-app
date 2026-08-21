# Hướng Dẫn Toàn Tập: Cấu Hình Google Cloud & Xuất Bản Ứng Dụng (Publish App)

Tài liệu này là cẩm nang từ A đến Z, hướng dẫn cách thiết lập tài khoản Google Cloud để ứng dụng Flutter của bạn có thể sử dụng tính năng **Đăng nhập Google** và **Sao lưu dữ liệu lên Google Drive**. Áp dụng phương pháp cấu hình trực tiếp (Direct Google Cloud) không cần thông qua Firebase.

---

## Bước 1: Khởi Tạo Dự Án Trên Google Cloud

1. Truy cập [Google Cloud Console](https://console.cloud.google.com/).
2. Nếu đây là lần đầu bạn dùng, hãy đồng ý với các điều khoản của Google.
3. Nhìn lên thanh menu trên cùng, nhấn vào **Select a project (Chọn một dự án)**, sau đó chọn **NEW PROJECT (DỰ ÁN MỚI)**.
4. Ở phần **Project name (Tên dự án)**, hãy đặt một tên dễ nhớ, ví dụ: `Food App Backup`.
5. Nhấn nút **Create (Tạo)** và chờ khoảng 10 giây để hệ thống thiết lập.
6. Khi tạo xong, hãy chắc chắn bạn đã chọn dự án vừa tạo ở thanh menu trên cùng.

---

## Bước 2: Bật Quyền Truy Cập Google Drive API

Ứng dụng cần được cấp phép thì mới có thể "nhìn thấy" và lưu file vào Google Drive.

1. Bấm vào ô tìm kiếm ở giữa thanh menu trên cùng, gõ chữ: `Google Drive API`.
2. Bấm vào kết quả đầu tiên hiện ra.
3. Nhấn nút **Enable (Bật)** màu xanh dương.
4. Sau khi bật xong, hệ thống sẽ tự chuyển bạn đến trang quản lý API của Drive.

---

## Bước 3: Cấu Hình Màn Hình Đồng Ý (OAuth Consent Screen)

Đây là màn hình thông báo sẽ hiện ra khi người dùng nhấn nút "Liên kết tài khoản" trên ứng dụng của bạn.

1. Ở menu bên trái màn hình, chọn **APIs & Services (API và Dịch vụ)** -> **OAuth consent screen (Màn hình xin phép OAuth)**.
2. Ở phần **User Type (Loại người dùng)**, chọn **External (Bên ngoài)**. *(Lựa chọn này cho phép bất kỳ ai có Gmail cũng dùng được).*
3. Nhấn **Create (Tạo)**.
4. Ở mục **App information (Thông tin ứng dụng)**, điền:
   - **App name:** `Food App`
   - **User support email:** Chọn email của bạn trong danh sách sổ xuống.
5. Cuộn xuống cuối cùng, ở mục **Developer contact information**, điền lại email của bạn vào ô trống. Nhấn **Save and Continue (Lưu và tiếp tục)**.
6. Ở bước **Scopes (Phạm vi)**, bạn không cần chọn gì cả, cứ kéo xuống cuối và nhấn **Save and Continue**.
7. Ở bước **Test users (Người dùng thử nghiệm)**, nhấn **Save and Continue** bỏ qua (vì lát nữa chúng ta sẽ Publish App nên không cần giới hạn người dùng thử nghiệm).
8. Nhấn **Back to Dashboard (Quay lại bảng điều khiển)**.

---

## Bước 4: Tạo Mã Khách Hàng (OAuth Client ID) Cho Android

Để Google biết chính xác yêu cầu đăng nhập đang đến từ ứng dụng nào, chúng ta phải khai báo mã gói (Package Name) và mã bảo mật (SHA-1) của máy tính dùng để build app.

1. Ở menu bên trái, chọn **Credentials (Thông tin xác thực)**.
2. Nhìn lên giữa màn hình, nhấn chữ **+ CREATE CREDENTIALS (+ TẠO THÔNG TIN XÁC THỰC)**.
3. Chọn **OAuth client ID (Mã ứng dụng khách OAuth)**.
4. Ở mục **Application type (Loại ứng dụng)**, thả xuống và chọn **Android**.
5. Đặt **Name** tùy ý (ví dụ: `Food App Android`).
6. Điền thông tin ứng dụng:
   - **Package name:** Nhập chính xác `com.romantic.foodapp.food_app`
   - **SHA-1 certificate fingerprint:** Copy đoạn mã dưới đây dán vào (đây là mã lấy trực tiếp từ máy của bạn):
     ```text
     24:3E:81:40:8B:8A:59:EA:0F:C6:51:02:4F:4A:AF:CE:27:5F:FC:C8
     ```
7. Nhấn **Create (Tạo)**. Một bảng thông báo "OAuth client created" sẽ hiện ra, bạn chỉ cần bấm **OK** để đóng lại.

---

## Bước 5: Xuất Bản Ứng Dụng (Publish App) - Dành Cho Mọi Người

Đến bước này, chỉ có những "Test users" (phải add tay từng người) mới đăng nhập được. Để khi bạn gửi file cài đặt (APK) cho bạn bè và ai cũng có thể tự đăng nhập, bạn phải xuất bản nó.

1. Ở menu bên trái, chọn lại **OAuth consent screen**.
2. Nhìn vào phần **Publishing status (Trạng thái xuất bản)**, bạn sẽ thấy nó đang để là chữ `Testing`.
3. Nhấn vào nút **PUBLISH APP (XUẤT BẢN ỨNG DỤNG)** ở ngay bên dưới.
4. Một bảng thông báo "Push to production?" hiện lên, bạn nhấn **Confirm (Xác nhận)**.

Lúc này, trạng thái sẽ chuyển thành **In production**. 

> [!WARNING]
> **CẢNH BÁO QUAN TRỌNG KHI ĐĂNG NHẬP:**
> Vì bạn đang phát hành ứng dụng cá nhân (chưa nộp phí 25$ cho Google và chưa có trang web riêng để verify), khi bạn bè của bạn bấm nút đăng nhập, họ sẽ gặp màn hình cảnh báo có dấu chấm than màu vàng: **"Google hasn't verified this app" (Google chưa xác minh ứng dụng này)**.
> 
> **Cách xử lý:** Hãy dặn bạn bè của bạn nhấn vào nút **Advanced (Nâng cao)** ở góc dưới bên trái, sau đó chọn dòng chữ **Go to Food App (unsafe) (Tiếp tục truy cập Food App - không an toàn)**. Mọi tính năng liên kết và sao lưu sẽ hoạt động bình thường 100%!

---
**Hoàn tất!** Giờ đây bạn có thể dùng lệnh `flutter build apk` để build file cài đặt và chia sẻ cho bất kỳ ai!
