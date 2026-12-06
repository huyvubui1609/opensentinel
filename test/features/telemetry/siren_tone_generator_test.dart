import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:opensentinel/features/telemetry/data/datasources/siren_tone_generator.dart';

void main() {
  group('SirenToneGenerator Tests', () {
    test('generateSirenWav produces a valid RIFF WAVE PCM buffer structure', () {
      const sampleRate = 22050;
      const duration = 1.0;
      final wavBytes = SirenToneGenerator.generateSirenWav(
        sampleRate: sampleRate,
        durationSeconds: duration,
      );

      // Total expected length: 44 header bytes + 22050 * 2 (16-bit mono) = 44144 bytes
      expect(wavBytes.length, 44 + (sampleRate * duration).toInt() * 2);

      // Verify RIFF header
      final riffTag = ascii.decode(wavBytes.sublist(0, 4));
      expect(riffTag, 'RIFF');

      // Verify WAVE identifier
      final waveTag = ascii.decode(wavBytes.sublist(8, 12));
      expect(waveTag, 'WAVE');

      // Verify fmt subchunk
      final fmtTag = ascii.decode(wavBytes.sublist(12, 16));
      expect(fmtTag, 'fmt ');

      // Verify data subchunk
      final dataTag = ascii.decode(wavBytes.sublist(36, 40));
      expect(dataTag, 'data');
    });

    test('generateSirenWav supports different sample rates and durations', () {
      final wavShort = SirenToneGenerator.generateSirenWav(
        sampleRate: 11025,
        durationSeconds: 0.5,
      );

      final expectedSamples = (11025 * 0.5).toInt();
      expect(wavShort.length, 44 + expectedSamples * 2);
    });
  });
}
