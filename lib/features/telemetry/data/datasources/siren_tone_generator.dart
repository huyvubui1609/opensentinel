import 'dart:math';
import 'dart:typed_data';

/// In-memory WAV audio tone generator for Emergency Siren without external audio asset dependencies (Task 2.3).
class SirenToneGenerator {
  const SirenToneGenerator._();

  /// Generates a 1-second 16-bit mono 22050Hz PCM WAV byte buffer with an oscillating siren sweep (700Hz - 1300Hz).
  static Uint8List generateSirenWav({int sampleRate = 22050, double durationSeconds = 1.2}) {
    final numSamples = (sampleRate * durationSeconds).toInt();
    final dataSize = numSamples * 2; // 16-bit = 2 bytes per sample
    final fileSize = 44 + dataSize;

    final buffer = ByteData(fileSize);

    // RIFF Chunk Descriptor
    buffer.setUint8(0, 0x52); // 'R'
    buffer.setUint8(1, 0x49); // 'I'
    buffer.setUint8(2, 0x46); // 'F'
    buffer.setUint8(3, 0x46); // 'F'
    buffer.setUint32(4, fileSize - 8, Endian.little);
    buffer.setUint8(8, 0x57);  // 'W'
    buffer.setUint8(9, 0x41);  // 'A'
    buffer.setUint8(10, 0x56); // 'V'
    buffer.setUint8(11, 0x45); // 'E'

    // "fmt " Sub-chunk
    buffer.setUint8(12, 0x66); // 'f'
    buffer.setUint8(13, 0x6D); // 'm'
    buffer.setUint8(14, 0x74); // 't'
    buffer.setUint8(15, 0x20); // ' '
    buffer.setUint32(16, 16, Endian.little); // Subchunk1Size (16 for PCM)
    buffer.setUint16(20, 1, Endian.little);  // AudioFormat (1 = PCM)
    buffer.setUint16(22, 1, Endian.little);  // NumChannels (1 = Mono)
    buffer.setUint32(24, sampleRate, Endian.little); // SampleRate
    buffer.setUint32(28, sampleRate * 2, Endian.little); // ByteRate (SampleRate * NumChannels * BitsPerSample/8)
    buffer.setUint16(32, 2, Endian.little);  // BlockAlign (NumChannels * BitsPerSample/8)
    buffer.setUint16(34, 16, Endian.little); // BitsPerSample (16 bits)

    // "data" Sub-chunk
    buffer.setUint8(36, 0x64); // 'd'
    buffer.setUint8(37, 0x61); // 'a'
    buffer.setUint8(38, 0x74); // 't'
    buffer.setUint8(39, 0x61); // 'a'
    buffer.setUint32(40, dataSize, Endian.little);

    // Audio samples (Wailing emergency frequency sweep 700Hz to 1300Hz)
    double phase = 0.0;
    const minFreq = 700.0;
    const maxFreq = 1300.0;
    const amplitude = 28000; // max 32767 for 16-bit

    for (int i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      // Oscillate frequency smoothly between minFreq and maxFreq
      final sweepCycle = (sin(2 * pi * (t / durationSeconds)) + 1.0) / 2.0;
      final currentFreq = minFreq + (maxFreq - minFreq) * sweepCycle;

      phase += 2 * pi * currentFreq / sampleRate;
      if (phase > 2 * pi) phase -= 2 * pi;

      final sampleValue = (sin(phase) * amplitude).toInt().clamp(-32768, 32767);
      buffer.setInt16(44 + i * 2, sampleValue, Endian.little);
    }

    return buffer.buffer.asUint8List();
  }
}
