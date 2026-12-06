import 'package:flutter_test/flutter_test.dart';
import 'package:opensentinel/features/streaming/data/datasources/webrtc_stats_isolate_engine.dart';

void main() {
  group('WebRtcStatsIsolateEngine Math Tests (NFR-03, Objective O1)', () {
    test('calculates Bitrate (kbps) correctly from bytesReceived delta', () {
      final input = {
        'reports': [
          {
            'type': 'inbound-rtp',
            'values': {
              'mediaType': 'video',
              'bytesReceived': 250000,
              'packetsReceived': 200,
              'packetsLost': 2,
              'framesDecoded': 60,
              'framesPerSecond': 30.0,
            },
          },
          {
            'type': 'candidate-pair',
            'values': {
              'state': 'succeeded',
              'nominated': true,
              'currentRoundTripTime': 0.045, // 45 ms in seconds
            },
          },
        ],
        'prevBytes': 125000,
        'prevFrames': 30,
        'prevTimestamp': 1000,
        'currentTimestamp': 2000, // 1.0 second delta
      };

      final result = parseWebRtcStatsInIsolate(input);

      // Delta bytes = 125,000 bytes.
      // Bitrate (kbps) = (125,000 * 8) / (1000 * 1.0) = 1,000 kbps
      expect(result['bitrateKbps'], 1000);
      expect(result['fps'], 30.0);
      expect(result['rttMs'], 45); // 0.045s -> 45ms

      // Packet loss = (2 / (200 + 2)) * 100 = 2 / 202 * 100 =~ 0.99%
      final loss = result['packetLossPercent'] as double;
      expect(loss, closeTo(0.99, 0.05));
    });

    test(
      'calculates FPS from delta frames when framesPerSecond is omitted',
      () {
        final input = {
          'reports': [
            {
              'type': 'inbound-rtp',
              'values': {
                'mediaType': 'video',
                'bytesReceived': 100000,
                'packetsReceived': 100,
                'packetsLost': 0,
                'framesDecoded': 90,
              },
            },
          ],
          'prevBytes': 50000,
          'prevFrames': 60,
          'prevTimestamp': 0,
          'currentTimestamp': 1000, // 1.0s delta
        };

        final result = parseWebRtcStatsInIsolate(input);

        // Delta frames = 30 over 1.0s = 30.0 FPS
        expect(result['fps'], 30.0);
        expect(result['packetLossPercent'], 0.0);
      },
    );

    test('handles zero packets and zero delta gracefully', () {
      final input = {
        'reports': [
          {
            'type': 'inbound-rtp',
            'values': {
              'mediaType': 'video',
              'bytesReceived': 0,
              'packetsReceived': 0,
              'packetsLost': 0,
              'framesDecoded': 0,
            },
          },
        ],
        'prevBytes': 0,
        'prevFrames': 0,
        'prevTimestamp': 1000,
        'currentTimestamp': 1000, // 0ms delta
      };

      final result = parseWebRtcStatsInIsolate(input);

      expect(result['bitrateKbps'], 0);
      expect(result['fps'], 0.0);
      expect(result['packetLossPercent'], 0.0);
      expect(result['rttMs'], 0);
    });

    test('extracts RTT when already in milliseconds', () {
      final input = {
        'reports': [
          {
            'type': 'candidate-pair',
            'values': {
              'state': 'succeeded',
              'currentRoundTripTime': 85.0, // already in ms
            },
          },
        ],
        'prevBytes': 0,
        'prevFrames': 0,
        'prevTimestamp': 0,
        'currentTimestamp': 1000,
      };

      final result = parseWebRtcStatsInIsolate(input);
      expect(result['rttMs'], 85);
    });
  });
}
