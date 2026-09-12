// Smoke Test chuẩn hóa cho Hương Vị App
// Kiểm tra ứng dụng có thể khởi tạo thành công mà không ném ra ngoại lệ nào.
//
// Lưu ý: SplashScreen sử dụng Lottie animation (chạy liên tục) và Future.delayed
// (6s timeout), nên KHÔNG thể dùng pumpAndSettle (nó sẽ timeout do animation
// không bao giờ "settle"). Thay vào đó, ta pump từng khoảng thời gian cụ thể
// để cho toàn bộ timer/animation hoàn tất.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_app/main.dart';

void main() {
  testWidgets('Hương Vị App khởi tạo thành công - Smoke Test', (WidgetTester tester) async {
    // Bọc MyApp trong ProviderScope vì ứng dụng sử dụng Riverpod
    await tester.pumpWidget(
      const ProviderScope(child: MyApp()),
    );

    // Frame đầu tiên: SplashScreen đang hiển thị
    await tester.pump();

    // Kiểm tra rằng MaterialApp đã khởi tạo thành công
    expect(find.byType(MaterialApp), findsOneWidget);

    // Pump qua splash timeout (6s) + fade out (1s) để SplashScreen hoàn tất
    // và giải phóng toàn bộ Future.delayed / AnimationController
    await tester.pump(const Duration(seconds: 7));

    // Pump thêm 1 frame cuối cùng để cây widget ổn định
    await tester.pump(const Duration(milliseconds: 500));
  });
}
