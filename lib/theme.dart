// lib/theme.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const kSpiderRed = Color(0xFFE63946);
const kSpiderDark = Color(0xFF0D0D0D);
const kSpiderCard = Color(0xFF1A1A2E);
const kSpiderAccent = Color(0xFF16213E);
const kSpiderGold = Color(0xFFFFD700);
const kSpiderGreen = Color(0xFF06D6A0);
const kSpiderBlue = Color(0xFF4CC9F0);

final spiderTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: kSpiderDark,
  colorScheme: const ColorScheme.dark(
    primary: kSpiderRed,
    secondary: kSpiderBlue,
    surface: kSpiderCard,
    onPrimary: Colors.white,
  ),
  textTheme: GoogleFonts.spaceGroteskTextTheme(
    const TextTheme(
      displayLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
      displayMedium: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      headlineLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      headlineMedium: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(color: Colors.white70),
      bodyMedium: TextStyle(color: Colors.white60),
    ),
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: kSpiderDark,
    elevation: 0,
    centerTitle: true,
    titleTextStyle: GoogleFonts.spaceGrotesk(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: Colors.white,
    ),
    iconTheme: const IconThemeData(color: Colors.white),
  ),
  cardTheme: CardThemeData(
    color: kSpiderCard,
    elevation: 8,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kSpiderRed,
      foregroundColor: Colors.white,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      textStyle: GoogleFonts.spaceGrotesk(
          fontWeight: FontWeight.w700, fontSize: 16),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: kSpiderAccent,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: kSpiderRed, width: 2),
    ),
    labelStyle: const TextStyle(color: Colors.white54),
    hintStyle: const TextStyle(color: Colors.white30),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: kSpiderRed,
    foregroundColor: Colors.white,
  ),
  useMaterial3: true,
);