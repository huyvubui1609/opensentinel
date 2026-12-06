import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opensentinel/core/theme/sentinel_theme.dart';
import 'package:opensentinel/features/streaming/domain/entities/stream_telemetry.dart';
import 'package:opensentinel/features/streaming/presentation/widgets/sentinel_osd_overlay.dart';

void main() {
  group('SentinelOsdOverlay Widget Tests (AGENTS.md Section 3)', () {
    testWidgets('renders node name and metrics properly', (tester) async {
      final telemetry = StreamTelemetry(
        fps: 30.0,
        rttMs: 65,
        bitrateKbps: 2400,
        packetLossPercent: 0.1,
        timestamp: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: SentinelTheme.darkTheme,
          home: Scaffold(
            body: Stack(
              children: [
                SentinelOsdOverlay(
                  nodeName: 'CAM-01 // PERIMETER',
                  telemetry: telemetry,
                  isLive: true,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('CAM-01 // PERIMETER'), findsOneWidget);
      expect(find.text('REC [LIVE]'), findsOneWidget);
      expect(find.text('30'), findsOneWidget); // FPS
      expect(find.text('65 ms'), findsOneWidget); // RTT
      expect(find.text('2400 kbps'), findsOneWidget); // Bitrate
      expect(find.text('0.1%'), findsOneWidget); // Loss
    });

    testWidgets('displays offline status when isLive is false', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: SentinelTheme.darkTheme,
          home: Scaffold(
            body: Stack(
              children: [
                SentinelOsdOverlay(
                  nodeName: 'CAM-OFFLINE',
                  telemetry: StreamTelemetry.initial(),
                  isLive: false,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('OFFLINE'), findsOneWidget);
    });

    testWidgets('OSD metric chips apply correct HUD colors', (tester) async {
      // Degraded metrics: FPS 18 (Amber), Latency 350ms (Amber), Loss 3.5% (Amber)
      final degradedTelemetry = StreamTelemetry(
        fps: 18.0,
        rttMs: 350,
        bitrateKbps: 800,
        packetLossPercent: 3.5,
        timestamp: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: SentinelTheme.darkTheme,
          home: Scaffold(
            body: Stack(
              children: [
                SentinelOsdOverlay(
                  nodeName: 'CAM-DEGRADED',
                  telemetry: degradedTelemetry,
                  isLive: true,
                ),
              ],
            ),
          ),
        ),
      );

      // Verify text presence
      expect(find.text('18'), findsOneWidget);
      expect(find.text('350 ms'), findsOneWidget);

      final fpsTextWidget = tester.widget<Text>(find.text('18'));
      expect(fpsTextWidget.style?.color, SentinelTheme.warning);

      final rttTextWidget = tester.widget<Text>(find.text('350 ms'));
      expect(rttTextWidget.style?.color, SentinelTheme.warning);
    });
  });
}
