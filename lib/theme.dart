import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ── Paleta ──────────────────────────────────────────────────────────────────
const kBg         = Color(0xFF0A0C10);
const kCard        = Color(0xFF0F1117);
const kBorder      = Color(0xFF1E2030);
const kCyan        = Color(0xFF06B6D4);
const kCyanLight   = Color(0xFF22D3EE);
const kBlue        = Color(0xFF3B82F6);
const kGreen       = Color(0xFF10B981);
const kRed         = Color(0xFFF43F5E);
const kAmber       = Color(0xFFF59E0B);
const kPurple      = Color(0xFF8B5CF6);
const kTextPrimary = Color(0xFFF0F2F5);
const kTextSec     = Color(0xFF9CA3AF);
const kTextMuted   = Color(0xFF4B5563);

// ── Gradientes ───────────────────────────────────────────────────────────────
const kGradCyan   = LinearGradient(colors: [Color(0xFF0891B2), Color(0xFF2563EB)], begin: Alignment.centerLeft, end: Alignment.centerRight);
const kGradGreen  = LinearGradient(colors: [Color(0xFF059669), Color(0xFF10B981)], begin: Alignment.centerLeft, end: Alignment.centerRight);
const kGradPurple = LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF4F46E5)], begin: Alignment.centerLeft, end: Alignment.centerRight);
const kGradAmber  = LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFF97316)], begin: Alignment.centerLeft, end: Alignment.centerRight);

// ── Tema ─────────────────────────────────────────────────────────────────────
ThemeData buildTheme() => ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: kBg,
  colorScheme: const ColorScheme.dark(
    primary: kCyan, secondary: kBlue, surface: kCard,
    onSurface: kTextPrimary, error: kRed,
  ),
  textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).apply(
    bodyColor: kTextPrimary, displayColor: kTextPrimary,
  ),
  appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0, foregroundColor: kTextPrimary),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(backgroundColor: Colors.transparent),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white.withOpacity(0.04),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white.withOpacity(0.1))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kCyan, width: 1.5)),
    hintStyle: const TextStyle(color: kTextMuted, fontSize: 14),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: kCyan, foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(vertical: 14),
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
  ),
  dividerColor: Colors.white.withOpacity(0.06),
);
