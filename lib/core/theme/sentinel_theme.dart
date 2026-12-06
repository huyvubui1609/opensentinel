import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

/// Tactical Mission Control Dark HUD Theme for OpenSentinel.
class SentinelTheme {
  const SentinelTheme._();

  // Tactical HUD Color Palette (AGENTS.md Section 3)
  static const Color background = Color(
    0xFF0B0F19,
  ); // Deep Obsidian / Space Cadet
  static const Color surface = Color(0xFF111827); // Rich Graphite Surface
  static const Color surfaceVariant = Color(
    0xFF1F2937,
  ); // Border / Card Variant
  static const Color primary = Color(
    0xFF10B981,
  ); // Sentinel Emerald (Active / Healthy)
  static const Color primaryDim = Color(0xFF065F46); // Deep Emerald
  static const Color secondary = Color(0xFF06B6D4); // Tactical Cyan Accent
  static const Color info = Color(0xFF3B82F6); // Electric Blue for Discovery
  static const Color error = Color(
    0xFFEF4444,
  ); // Crimson Red (Sirens / Breach / Errors)
  static const Color warning = Color(
    0xFFF59E0B,
  ); // Amber (Degraded Bitrate / Warning)

  static const Color textPrimary = Color(
    0xFFF9FAFB,
  ); // High-contrast White (Contrast > 15:1 WCAG AA)
  static const Color textSecondary = Color(0xFF9CA3AF); // Muted Gray
  static const Color textMuted = Color(0xFF6B7280); // Faint Slate
  static const Color border = Color(0xFF1F2937);

  // Monospace font styling for telemetry & status HUD (Roboto Mono / JetBrains Mono fallback)
  static const TextStyle telemetryStyle = TextStyle(
    fontFamily: 'monospace',
    letterSpacing: 0.8,
    fontWeight: FontWeight.w500,
  );

  /// Dynamic OSD color coding for FPS meter:
  /// - Green (>= 28 FPS)
  /// - Amber (15 - 27 FPS)
  /// - Red (< 15 FPS)
  static Color getFpsColor(double fps) {
    if (fps >= 28) return primary;
    if (fps >= 15) return warning;
    return error;
  }

  /// Dynamic OSD color coding for Latency (RTT) meter:
  /// - Green (< 200ms)
  /// - Amber (200 - 500ms)
  /// - Red (> 500ms)
  static Color getLatencyColor(int rttMs) {
    if (rttMs < AppConstants.maxHealthyLatencyMs) return primary;
    if (rttMs <= AppConstants.degradedLatencyMs) return warning;
    return error;
  }

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: primary,
      onPrimary: Colors.black,
      secondary: secondary,
      onSecondary: Colors.black,
      error: error,
      onError: Colors.black,
      surface: surface,
      onSurface: textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: colorScheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          fontFamily: 'monospace',
        ),
        iconTheme: IconThemeData(color: primary),
      ),
      cardTheme: const CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: border, width: 1),
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: surfaceVariant,
        side: BorderSide(color: border),
        labelStyle: TextStyle(
          color: textPrimary,
          fontFamily: 'monospace',
          fontSize: 12,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.black,
          minimumSize: const Size(
            AppConstants.minInteractiveTargetSize,
            AppConstants.minInteractiveTargetSize,
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.8,
            fontFamily: 'monospace',
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size(
            AppConstants.minInteractiveTargetSize,
            AppConstants.minInteractiveTargetSize,
          ),
          side: const BorderSide(color: primary),
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.8,
            fontFamily: 'monospace',
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            AppConstants.minInteractiveTargetSize,
            AppConstants.minInteractiveTargetSize,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.1,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
        ),
        bodyLarge: TextStyle(color: textPrimary),
        bodyMedium: TextStyle(color: textSecondary),
        bodySmall: TextStyle(color: textMuted),
      ),
    );
  }
}
