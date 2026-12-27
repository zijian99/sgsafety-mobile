import 'package:material_ui/material_ui.dart';

/// sgsafety 初音水蓝配色系统（与官网 sgsafety-next 视觉一致）
class AppColors {
  const AppColors._();

  static const Color miku50 = Color(0xFFEDFDFF);
  static const Color miku100 = Color(0xFFCFF8FC);
  static const Color miku200 = Color(0xFF9FF0F8);
  static const Color miku300 = Color(0xFF67E4F2);
  static const Color miku400 = Color(0xFF39D5E6);
  static const Color miku500 = Color(0xFF22C4D8);
  static const Color miku600 = Color(0xFF0EA5BE);
  static const Color miku700 = Color(0xFF0B879E);

  static const Color canvas = Color(0xFFF5FCFE);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF0F172A);
  static const Color muted = Color(0xFF475569);
  static const Color subtle = Color(0xFF94A3B8);

  static const Color emergencyCoral = Color(0xFFFF3B6B);
  static const Color emergencyDark = Color(0xFFE11D48);
  static const Color warningAmber = Color(0xFFD97706);
  static const Color okEmerald = Color(0xFF059669);
}

class AppAssets {
  const AppAssets._();

  static const String heroResponder = 'assets/illustrations/hero-responder.webp';
  static const String roleCitizen = 'assets/illustrations/role-citizen.webp';
  static const String roleDispatcher = 'assets/illustrations/role-dispatcher.webp';
  static const String roleTechnician = 'assets/illustrations/role-technician.webp';
  static const String roleAiCopilot = 'assets/illustrations/role-ai-copilot.webp';
  static const String authWelcome = 'assets/illustrations/auth-welcome.webp';
}

ThemeData buildSgSafetyTheme({bool highContrast = false}) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.miku500,
    primary: AppColors.miku600,
    secondary: AppColors.miku400,
    error: AppColors.emergencyCoral,
    surface: highContrast ? Colors.white : AppColors.surface,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: highContrast ? Colors.white : AppColors.canvas,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: AppColors.ink,
        fontSize: 20,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: highContrast ? AppColors.ink : AppColors.miku200.withValues(alpha: 0.8),
          width: highContrast ? 1.8 : 1,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: highContrast ? Colors.white : const Color(0xFFF3F7F9),
      isDense: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      hintStyle: const TextStyle(
        color: AppColors.subtle,
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ),
      labelStyle: const TextStyle(
        color: AppColors.muted,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      floatingLabelStyle: const TextStyle(
        color: AppColors.miku700,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      prefixIconColor: AppColors.subtle,
      suffixIconColor: AppColors.subtle,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2EBF0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: highContrast ? AppColors.ink : const Color(0xFFE2EBF0),
          width: highContrast ? 1.5 : 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.miku500, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.emergencyCoral, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.emergencyCoral, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.miku600,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        side: BorderSide(color: highContrast ? AppColors.ink : AppColors.miku300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
