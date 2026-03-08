import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const double _radius = 8.0;

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    textTheme: GoogleFonts.poppinsTextTheme(Typography.material2021().black),
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      // background: Color(0xFFFFFFFF),
      background: Colors.grey[100],
      onBackground: const Color(0xFF09090B),
      // surface: Color(0xFFFFFFFF),
      surface: Colors.grey[100]!,
      onSurface: const Color(0xFF09090B),
      // onSurface: Colors.grey[200]!,
      // primary: Color(0xFF7C3AED),
      // primary: Color(0xFF1E3A8A),
      primary: const Color(0xFF3B82F6),
      // onPrimary: const Color(0xFF09090B),
      onPrimary: const Color(0xFFF3F4F6),
      onPrimaryContainer: const Color(0xFFF8FAFC),
      secondary: const Color(0xFFF3F4F6),
      onSecondary: const Color(0xFF1F2937),
      tertiary: const Color(0xFFF3F4F6),
      onTertiary: const Color(0xFF1F2937),
      error: const Color(0xFFEF4444),
      onError: const Color(0xFFF8FAFC),
    ),
    scaffoldBackgroundColor: const Color(0xFFFFFFFF),
    cardColor: Colors.grey[100],
    dividerColor: const Color(0xFFE5E7EB),
    disabledColor: const Color(0xFF6B7280),
    // shadowColor: const Color(0xFF7C3AED).withOpacity(0.1),
    shadowColor: const Color(0xFFFFFFFF),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
    ),
    // textTheme: Typography.material2021().black,
    cardTheme: CardTheme(
      // color: Colors.grey[100],
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
      ),
    ),
    dialogBackgroundColor: Colors.grey[200],
    appBarTheme: const AppBarTheme().copyWith(
      iconTheme: const IconThemeData().copyWith(
        color: const Color(0xFFF3F4F6)
      )
    )
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    textTheme: GoogleFonts.poppinsTextTheme(Typography.material2021().white),
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      background: Color(0xFF09090B),
      onBackground: Color(0xFFF8FAFC),
      surface: Color(0xFF09090B),
      onSurface: Color(0xFFF8FAFC),
      // primary: Color(0xFF6D28D9),
      primary: Color(0xFF3B82F6),
      onPrimary: Color(0xFFF8FAFC),
      secondary: Color(0xFF1F2937),
      onSecondary: Color(0xFFF8FAFC),
      tertiary: Color(0xFF1F2937),
      onTertiary: Color(0xFFF8FAFC),
      error: Color(0xFF7F1D1D),
      onError: Color(0xFFF8FAFC),
    ),
    scaffoldBackgroundColor: const Color(0xFF09090B),
    cardColor: Colors.grey[900],
    dividerColor: const Color(0xFF1F2937),
    disabledColor: const Color(0xFF9CA3AF),
    shadowColor: const Color(0xFF6D28D9).withOpacity(0.1),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_radius),
        borderSide: const BorderSide(color: Color(0xFF1F2937)),
      ),
    ),
    // textTheme: Typography.material2021().white,
    cardTheme: CardTheme(
      color: Colors.grey[900],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
      ),
    ),
    dialogBackgroundColor: Colors.grey[900]
  );

  static const chartColors = {
    'light': [
      Color(0xFF1E3A8A),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
      Color(0xFFF97316),
      Color(0xFFEF4444),
    ],
    'dark': [
      Color(0xFF3B82F6),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
      Color(0xFFD946EF),
      Color(0xFFF43F5E),
    ],
  };

}