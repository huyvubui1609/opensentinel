import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/stream_telemetry.dart';

/// Top-level isolate computation function for WebRTC getStats parsing (NFR-03).
/// Must be top-level or static to run inside Dart Isolates via compute().
Map<String, dynamic> parseWebRtcStatsInIsolate(Map<String, dynamic> input) {
  final rawReports = input['reports'] as List<dynamic>;
  final prevBytes = (input['prevBytes'] as num?)?.toInt() ?? 0;
  final prevFrames = (input['prevFrames'] as num?)?.toInt() ?? 0;
  final prevTimestamp = (input['prevTimestamp'] as num?)?.toInt() ?? 0;
  final currentTimestamp =
      (input['currentTimestamp'] as num?)?.toInt() ??
      DateTime.now().millisecondsSinceEpoch;

  int currentBytes = prevBytes;
  int currentFrames = prevFrames;
  int packetsReceived = 0;
  int packetsLost = 0;
  double fps = 0.0;
  int rttMs = 0;

  for (final report in rawReports) {
    if (report is! Map) continue;
    final type = report['type']?.toString();
    final values = report['values'] as Map?;
    if (values == null) continue;

    // Parse inbound video RTP stream stats
    if (type == 'inbound-rtp' || type == 'inboundrtp') {
      final mediaType =
          values['mediaType']?.toString() ?? values['kind']?.toString();
      if (mediaType == null || mediaType == 'video') {
        final b = _parseInt(values['bytesReceived']);
        if (b != null && b > 0) currentBytes = b;

        final pr = _parseInt(values['packetsReceived']);
        if (pr != null) packetsReceived = pr;

        final pl = _parseInt(values['packetsLost']);
        if (pl != null) packetsLost = pl;

        final fd = _parseInt(values['framesDecoded']);
        if (fd != null && fd > 0) currentFrames = fd;

        final reportedFps = _parseDouble(values['framesPerSecond']);
        if (reportedFps != null && reportedFps > 0) {
          fps = reportedFps;
        }
      }
    }

    // Parse candidate-pair for RTT latency
    if (type == 'candidate-pair' || type == 'candidatepair') {
      final state = values['state']?.toString();
      final nominated =
          values['nominated'] == true ||
          values['nominated']?.toString() == 'true';
      if (nominated || state == 'succeeded') {
        final rawRtt =
            _parseDouble(values['currentRoundTripTime']) ??
            _parseDouble(values['roundTripTime']);
        if (rawRtt != null) {
          // If value is less than 5.0, it is likely in seconds (e.g. 0.015s = 15ms)
          rttMs = rawRtt < 5.0 ? (rawRtt * 1000).round() : rawRtt.round();
        }
      }
    }
  }

  // Calculate Delta time in seconds
  final deltaMs = currentTimestamp - prevTimestamp;
  final deltaSec = deltaMs > 0 ? deltaMs / 1000.0 : 1.0;

  // Calculate Bitrate (kbps) = (deltaBytes * 8) / (1000 * deltaSec)
  int bitrateKbps = 0;
  if (prevBytes > 0 && currentBytes >= prevBytes && deltaSec > 0) {
    final deltaBytes = currentBytes - prevBytes;
    bitrateKbps = ((deltaBytes * 8) / (1000 * deltaSec)).round();
  }

  // Calculate FPS fallback if not directly reported by WebRTC
  if (fps <= 0.0 &&
      prevFrames > 0 &&
      currentFrames >= prevFrames &&
      deltaSec > 0) {
    final deltaFrames = currentFrames - prevFrames;
    fps = deltaFrames / deltaSec;
  }

  // Calculate Packet Loss Percentage = (packetsLost / (packetsReceived + packetsLost)) * 100%
  double packetLossPercent = 0.0;
  final totalPackets = packetsReceived + packetsLost;
  if (totalPackets > 0 && packetsLost >= 0) {
    packetLossPercent = (packetsLost / totalPackets) * 100.0;
    if (packetLossPercent < 0.0) packetLossPercent = 0.0;
    if (packetLossPercent > 100.0) packetLossPercent = 100.0;
  }

  return {
    'fps': fps,
    'rttMs': rttMs,
    'bitrateKbps': bitrateKbps,
    'packetLossPercent': packetLossPercent,
    'bytesReceived': currentBytes,
    'packetsReceived': packetsReceived,
    'packetsLost': packetsLost,
    'timestamp': currentTimestamp,
  };
}

int? _parseInt(dynamic val) {
  if (val == null) return null;
  if (val is int) return val;
  if (val is num) return val.toInt();
  return int.tryParse(val.toString());
}

double? _parseDouble(dynamic val) {
  if (val == null) return null;
  if (val is double) return val;
  if (val is num) return val.toDouble();
  return double.tryParse(val.toString());
}

/// WebRTC Stats Engine offloading parsing and math to Dart Isolate (NFR-03).
@injectable
class WebRtcStatsIsolateEngine {
  Timer? _pollingTimer;
  RTCPeerConnection? _peerConnection;
  final StreamController<StreamTelemetry> _telemetryController =
      StreamController<StreamTelemetry>.broadcast();

  int _lastBytesReceived = 0;
  int _lastFramesDecoded = 0;
  int _lastTimestamp = 0;

  Stream<StreamTelemetry> get telemetryStream => _telemetryController.stream;

  /// Starts polling getStats() every 1000ms and computing metrics in an isolate.
  void startMonitoring(RTCPeerConnection pc) {
    stopMonitoring();
    _peerConnection = pc;
    _lastBytesReceived = 0;
    _lastFramesDecoded = 0;
    _lastTimestamp = DateTime.now().millisecondsSinceEpoch;

    _pollingTimer = Timer.periodic(const Duration(milliseconds: 1000), (
      _,
    ) async {
      await _pollAndComputeStats();
    });
  }

  Future<void> _pollAndComputeStats() async {
    if (_peerConnection == null) return;

    try {
      final reports = await _peerConnection!.getStats();
      final serializedReports = reports.map((r) {
        return {
          'id': r.id,
          'type': r.type,
          'timestamp': r.timestamp,
          'values': Map<String, dynamic>.from(r.values),
        };
      }).toList();

      final now = DateTime.now().millisecondsSinceEpoch;
      final input = {
        'reports': serializedReports,
        'prevBytes': _lastBytesReceived,
        'prevFrames': _lastFramesDecoded,
        'prevTimestamp': _lastTimestamp,
        'currentTimestamp': now,
      };

      // Offload decoding & stats calculation to background Isolate (NFR-03)
      final result = await compute(parseWebRtcStatsInIsolate, input);

      _lastBytesReceived = (result['bytesReceived'] as num).toInt();
      _lastTimestamp = (result['timestamp'] as num).toInt();

      final telemetry = StreamTelemetry(
        fps: (result['fps'] as num).toDouble(),
        rttMs: (result['rttMs'] as num).toInt(),
        bitrateKbps: (result['bitrateKbps'] as num).toInt(),
        packetLossPercent: (result['packetLossPercent'] as num).toDouble(),
        bytesReceived: _lastBytesReceived,
        packetsReceived: (result['packetsReceived'] as num).toInt(),
        packetsLost: (result['packetsLost'] as num).toInt(),
        timestamp: DateTime.fromMillisecondsSinceEpoch(now),
      );

      _telemetryController.add(telemetry);
    } catch (e) {
      AppLogger.w('WebRtcStatsIsolateEngine polling warning: $e');
    }
  }

  void stopMonitoring() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _peerConnection = null;
  }

  Future<void> dispose() async {
    stopMonitoring();
    await _telemetryController.close();
  }
}
