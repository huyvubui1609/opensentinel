import 'dart:async';
import 'dart:convert';

import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/app_logger.dart';
import '../dtos/control_protocol_dto.dart';

/// Manages the full-duplex WebRTC RTCDataChannel ('sentinel-control') for remote control and telemetry (Task 2.2).
@lazySingleton
class DataChannelManager {
  RTCDataChannel? _dataChannel;
  final StreamController<Map<String, dynamic>> _incomingJsonController =
      StreamController<Map<String, dynamic>>.broadcast();

  RTCDataChannel? get dataChannel => _dataChannel;
  bool get isReady =>
      _dataChannel != null &&
      _dataChannel!.state == RTCDataChannelState.RTCDataChannelOpen;

  Stream<Map<String, dynamic>> get messageStream =>
      _incomingJsonController.stream;

  /// Binds an established or newly received RTCDataChannel.
  void attachDataChannel(RTCDataChannel channel) {
    _dataChannel = channel;
    AppLogger.i('DataChannelManager: Attached data channel "${channel.label}" (ID: ${channel.id})');

    channel.onDataChannelState = (state) {
      AppLogger.i('DataChannel "${channel.label}" state changed to: $state');
    };

    channel.onMessage = (RTCDataChannelMessage message) {
      if (message.isBinary) return;

      final text = message.text;
      final parsed = ControlProtocolDto.parseRawJson(
        text,
        maxBytes: AppConstants.maxSignalingPayloadBytes,
      );

      if (parsed != null) {
        _incomingJsonController.add(parsed);
      } else {
        AppLogger.w('DataChannel: Rejected malformed or oversized payload');
      }
    };
  }

  /// Sends a structured JSON payload over the active RTCDataChannel.
  bool sendJson(Map<String, dynamic> payload) {
    if (_dataChannel == null) {
      AppLogger.w('Cannot send DataChannel message: channel is null');
      return false;
    }

    try {
      final text = jsonEncode(payload);
      _dataChannel!.send(RTCDataChannelMessage(text));
      return true;
    } catch (e) {
      AppLogger.e('Failed to send DataChannel message: $e');
      return false;
    }
  }

  /// Detaches and resets the data channel state.
  void detach() {
    if (_dataChannel != null) {
      try {
        _dataChannel!.close();
      } catch (_) {}
      _dataChannel = null;
      AppLogger.i('DataChannelManager detached.');
    }
  }

  /// Disposes the manager and closes streams.
  Future<void> dispose() async {
    detach();
    await _incomingJsonController.close();
  }
}
