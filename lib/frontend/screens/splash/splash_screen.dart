import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../../core_ui/theme/app_theme.dart';
import '../../core_ui/widgets/app_background.dart';
import '../main_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _lottieController;
  bool _isFadingOut = false;
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();
    _lottieController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3), // Thời gian dự phòng trước khi onLoaded xác định thời lượng gốc
    );

    // Kế hoạch dự phòng (Fallback timeout): Đảm bảo không bao giờ bị treo màn hình Splash quá 6 giây
    Future.delayed(const Duration(seconds: 6), () {
      if (mounted && !_isFadingOut && !_isCompleted) {
        _startFadeOut();
      }
    });
  }

  void _startFadeOut() {
    if (!mounted || _isFadingOut) return;
    setState(() => _isFadingOut = true);

    // Sau khi hiệu ứng mờ dần (1000ms) hoàn tất, gỡ bỏ hoàn toàn lớp Splash khỏi cây widget
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() => _isCompleted = true);
      }
    });
  }

  @override
  void dispose() {
    _lottieController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Khi Splash đã dissolved (tan tan hết), chỉ trả về đúng MainScreen bên dưới
    if (_isCompleted) {
      return const MainScreen();
    }

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: Stack(
        children: [
          // Lớp đáy: MainScreen được load và chuẩn bị dữ liệu ngầm từ bên dưới
          const MainScreen(),

          // Lớp phủ Splash Screen: Từ từ mờ đi theo thiết kế Wabi-Sabi Zen
          IgnorePointer(
            ignoring: _isFadingOut, // Cho phép chạm qua MainScreen ngay khi bắt đầu mờ
            child: AnimatedOpacity(
              opacity: _isFadingOut ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeInOut,
              child: AppBackground(
                isActive: true,
                child: Center(
                  child: SizedBox(
                    width: 320,
                    height: 320,
                    child: Lottie.asset(
                      'assets/animations/cat_paws.json',
                      controller: _lottieController,
                      fit: BoxFit.contain,
                      onLoaded: (composition) {
                        // Cập nhật đúng thời gian của animation
                        _lottieController.duration = composition.duration;
                        _lottieController.forward().whenComplete(() {
                          // Ngay khi animation mèo chạy xong 1 vòng, bắt đầu từ từ ẩn đi
                          _startFadeOut();
                        });
                      },
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint("Lỗi tải animation Lottie: $error");
                        Future.delayed(const Duration(milliseconds: 1200), _startFadeOut);
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
