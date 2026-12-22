import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colores Command Center (basados en Dashboard v2)
  static const Color slate950 = Color(0xFF020617);
  static const Color slate900 = Color(0xFF0F172A);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate700 = Color(0xFF334155);

  static const Color blue400 = Color(0xFF60A5FA);
  static const Color blue600 = Color(0xFF2563EB);
  static const Color cyan400 = Color(0xFF22D3EE);

  static const Color fuchsia500 = Color(0xFFD946EF);
  static const Color pink400 = Color(0xFFF472B6);
  static const Color pink600 = Color(0xFFDB2777);
  static const Color pink900 = Color(0xFF831843);

  static const Color red600 = Color(0xFFDC2626);
  static const Color red900 = Color(0xFF7F1D1D);
  static const Color amber400 = Color(0xFFFBBF24);
  static const Color orange500 = Color(0xFFF97316);

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: slate950,
    colorScheme: const ColorScheme.dark(
      primary: blue600,
      secondary: cyan400,
      surface: Color(
        0x05FFFFFF,
      ), // Fondo de tarjetas traslúcido para Glassmorphism
      onSurface: Colors.white,
      error: red600,
    ),
    textTheme: GoogleFonts.montserratTextTheme(
      const TextTheme(
        headlineLarge: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        headlineMedium: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        titleLarge: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        bodyLarge: TextStyle(color: Colors.white70),
        bodyMedium: TextStyle(color: Colors.white70),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
    ),
  );
}
