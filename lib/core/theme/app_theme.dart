import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';

class AppTheme {
  AppTheme._();

  static const String _headingFont = 'Poppins';
  static const String _bodyFont = 'Inter';
  static const List<String> _headingFallback = [
    'Poppins',
    'Roboto',
    'sans-serif',
  ];
  static const List<String> _bodyFallback = [
    'Inter',
    'Roboto',
    'sans-serif',
  ];

  static TextTheme _buildTextTheme(Color headingColor, Color bodyColor, Color mutedColor) {
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: _headingFont,
        fontFamilyFallback: _headingFallback,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: headingColor,
      ),
      headlineMedium: TextStyle(
        fontFamily: _headingFont,
        fontFamilyFallback: _headingFallback,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: headingColor,
      ),
      headlineSmall: TextStyle(
        fontFamily: _headingFont,
        fontFamilyFallback: _headingFallback,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: headingColor,
      ),
      titleLarge: TextStyle(
        fontFamily: _headingFont,
        fontFamilyFallback: _headingFallback,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: headingColor,
      ),
      titleMedium: TextStyle(
        fontFamily: _headingFont,
        fontFamilyFallback: _headingFallback,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: headingColor,
      ),
      titleSmall: TextStyle(
        fontFamily: _bodyFont,
        fontFamilyFallback: _bodyFallback,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: headingColor,
      ),
      bodyLarge: TextStyle(
        fontFamily: _bodyFont,
        fontFamilyFallback: _bodyFallback,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: bodyColor,
      ),
      bodyMedium: TextStyle(
        fontFamily: _bodyFont,
        fontFamilyFallback: _bodyFallback,
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: bodyColor,
      ),
      bodySmall: TextStyle(
        fontFamily: _bodyFont,
        fontFamilyFallback: _bodyFallback,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.35,
        color: mutedColor,
      ),
      labelLarge: TextStyle(
        fontFamily: _headingFont,
        fontFamilyFallback: _headingFallback,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: headingColor,
      ),
      labelSmall: TextStyle(
        fontFamily: _bodyFont,
        fontFamilyFallback: _bodyFallback,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: mutedColor,
      ),
    );
  }

  static ThemeData get lightTheme {
    final textTheme = _buildTextTheme(
      AppColors.nearBlack,
      AppColors.darkGrey,
      AppColors.mediumGrey,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBackground,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primaryRed,
        onPrimary: AppColors.white,
        primaryContainer: AppColors.softRed,
        onPrimaryContainer: AppColors.darkRed,
        secondary: AppColors.nearBlack,
        onSecondary: AppColors.white,
        surface: AppColors.white,
        onSurface: AppColors.nearBlack,
        surfaceContainerHighest: AppColors.lightBackground,
        outline: AppColors.border,
        error: AppColors.error,
        onError: AppColors.white,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.nearBlack,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryRed,
          foregroundColor: AppColors.white,
          elevation: 0,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: _headingFont,
            fontFamilyFallback: _headingFallback,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.nearBlack,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: const BorderSide(color: AppColors.border, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontFamily: _headingFont,
            fontFamilyFallback: _headingFallback,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primaryRed, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.mediumGrey),
        labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.darkGrey),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.lightBackground,
        selectedColor: AppColors.softRed,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        labelStyle: textTheme.labelSmall?.copyWith(color: AppColors.darkGrey),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.softRed,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: _bodyFont,
            fontFamilyFallback: _bodyFallback,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.primaryRed : AppColors.mediumGrey,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 23,
            color: selected ? AppColors.primaryRed : AppColors.mediumGrey,
          );
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 1,
      ),
    );
  }

  static ThemeData get darkTheme {
    final textTheme = _buildTextTheme(
      AppColors.white,
      const Color(0xFFDADAE0),
      const Color(0xFF9C9CA8),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBackground,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryRedBright,
        onPrimary: AppColors.white,
        primaryContainer: AppColors.softRedDark,
        onPrimaryContainer: Color(0xFFFFCDD2),
        secondary: AppColors.white,
        onSecondary: AppColors.nearBlack,
        surface: AppColors.darkSurface,
        onSurface: AppColors.white,
        surfaceContainerHighest: AppColors.darkSurfaceElevated,
        outline: AppColors.darkBorder,
        error: Color(0xFFEF5350),
        onError: AppColors.white,
      ),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkSurface,
        foregroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
        shape: const Border(
          bottom: BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.darkBorder, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryRedBright,
          foregroundColor: AppColors.white,
          elevation: 0,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: const BorderSide(color: AppColors.darkBorder, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurfaceElevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primaryRedBright, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        indicatorColor: AppColors.softRedDark,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: _bodyFont,
            fontFamilyFallback: _bodyFallback,
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.primaryRedBright : const Color(0xFF9C9CA8),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 23,
            color: selected ? AppColors.primaryRedBright : const Color(0xFF9C9CA8),
          );
        }),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkBorder,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
