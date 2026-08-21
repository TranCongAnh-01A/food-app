import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Wabi-Sabi Zen Colors (Synced with tokens.css)
  static const Color bg = Color(0xFFF4EFE6);
  static const Color bgDeep = Color(0xFFEAE2D3);
  static const Color surface = Color(0xFFFBF8F2);
  static const Color surfaceSoft = Color(0xFFF6F1E8);
  
  static const Color ink = Color(0xFF3A332B);
  static const Color oak = Color(0xFF6B5541);
  static const Color oakSoft = Color(0xFF8A7360);
  static const Color pebble = Color(0xFF8C8579);
  static const Color pebbleLight = Color(0xFFD8D2C6);
  static const Color pebbleLightest = Color(0xFFEDE8DE);

  static const Color terracotta = Color(0xFFC1693F);
  static const Color terracottaDeep = Color(0xFFA6512C);
  static const Color terracottaSoft = Color(0xFFE3B08C);

  static const Color matcha = Color(0xFF7C8B6F);
  static const Color matchaDeep = Color(0xFF5F6E53);
  static const Color matchaSoft = Color(0xFFC7D0BB);

  static const Color danger = Color(0xFFB4523A);
  static const Color dangerSoft = Color(0xFFEFD9CE);
  static const Color dangerDeep = Color(0xFF8B3C27);

  // Backward compatibility for old widgets
  static const Color accent = terracotta;
  static const Color accentLight = terracottaSoft;
  static const Color headingColor = oak;
  static const Color bodyColor = pebble;

  static ThemeData get theme {
    final baseTextTheme = GoogleFonts.karlaTextTheme();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: bg,
      fontFamily: GoogleFonts.karla().fontFamily, // Đặt font Karla làm chuẩn cho mọi text mặc định
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZenPageTransitionBuilder(),
          TargetPlatform.iOS: ZenPageTransitionBuilder(),
          TargetPlatform.windows: ZenPageTransitionBuilder(),
        },
      ),
      colorScheme: const ColorScheme.light(
        primary: oak,
        secondary: terracotta,
        surface: surface,
        error: danger,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: GoogleFonts.spectral(
          color: oak,
          fontSize: 32,
          fontWeight: FontWeight.w600,
          fontStyle: FontStyle.italic, // Chất Nàng Thơ / Wabi-Sabi thơ mộng theo tokens.css
          letterSpacing: -0.5,
        ),
        displayMedium: GoogleFonts.spectral(
          color: oak,
          fontSize: 24,
          fontWeight: FontWeight.w600,
          fontStyle: FontStyle.italic,
        ),
        headlineLarge: GoogleFonts.spectral(
          color: oak,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          fontStyle: FontStyle.italic,
        ),
        titleLarge: GoogleFonts.spectral(
          color: oak,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: GoogleFonts.spectral(
          color: oak,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.karla(
          color: oak,
          fontSize: 16,
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.karla(
          color: pebble,
          fontSize: 14,
          height: 1.5,
        ),
        labelLarge: GoogleFonts.karla(
          color: pebble,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Bộ điều khiển chuyển trang Zen mượt mà (Fade-in + Slide-up 5%) cho toàn bộ ứng dụng
class ZenPageTransitionBuilder extends PageTransitionsBuilder {
  const ZenPageTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (route.isFirst) {
      return child;
    }

    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    return FadeTransition(
      opacity: curvedAnimation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.0, 0.05), // Trượt nhẹ nhàng từ dưới lên (5%)
          end: Offset.zero,
        ).animate(curvedAnimation),
        child: child,
      ),
    );
  }
}
