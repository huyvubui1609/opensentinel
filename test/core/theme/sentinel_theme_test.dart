import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opensentinel/core/theme/sentinel_theme.dart';

void main() {
  group('SentinelTheme OSD Metric Color Coding (AGENTS.md Section 3)', () {
    test('FPS dynamic color thresholds', () {
      // FPS >= 28 -> Sentinel Emerald Green
      expect(SentinelTheme.getFpsColor(30.0), equals(SentinelTheme.primary));
      expect(SentinelTheme.getFpsColor(28.0), equals(SentinelTheme.primary));

      // 15 <= FPS < 28 -> Amber
      expect(SentinelTheme.getFpsColor(27.9), equals(SentinelTheme.warning));
      expect(SentinelTheme.getFpsColor(15.0), equals(SentinelTheme.warning));

      // FPS < 15 -> Crimson Red
      expect(SentinelTheme.getFpsColor(14.9), equals(SentinelTheme.error));
      expect(SentinelTheme.getFpsColor(0.0), equals(SentinelTheme.error));
    });

    test('Latency (RTT) dynamic color thresholds', () {
      // Latency < 200ms -> Sentinel Emerald Green (Objective O1)
      expect(SentinelTheme.getLatencyColor(50), equals(SentinelTheme.primary));
      expect(SentinelTheme.getLatencyColor(199), equals(SentinelTheme.primary));

      // 200ms <= Latency <= 500ms -> Amber
      expect(SentinelTheme.getLatencyColor(200), equals(SentinelTheme.warning));
      expect(SentinelTheme.getLatencyColor(500), equals(SentinelTheme.warning));

      // Latency > 500ms -> Crimson Red
      expect(SentinelTheme.getLatencyColor(501), equals(SentinelTheme.error));
      expect(SentinelTheme.getLatencyColor(1200), equals(SentinelTheme.error));
    });

    test('darkTheme configured with Dark Brightness and Material 3', () {
      final theme = SentinelTheme.darkTheme;
      expect(theme.brightness, equals(Brightness.dark));
      expect(theme.useMaterial3, isTrue);
      expect(theme.scaffoldBackgroundColor, equals(SentinelTheme.background));
    });
  });
}
