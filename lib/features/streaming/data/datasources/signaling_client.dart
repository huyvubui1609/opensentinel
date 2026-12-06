import 'dart:async';
import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/signaling_message.dart';

/// WebSocket client for Command Center to handshake with Android Edge Node (NFR-04).
@injectable
class SignalingClient {
  WebSocketChannel? _channel;
  StreamSubscription? _subscription;
  final StreamController<SignalingMessage> _messageController =
      StreamController<SignalingMessage>.broadcast();

  bool get isConnected => _channel != null;
  Stream<SignalingMessage> get onMessage => _messageController.stream;

  /// Connects to the Edge Node signaling server (e.g. ws://192.168.1.100:8888/ws/signaling).
  Future<void> connect(String url) async {
    await disconnect();

    try {
      final uri = Uri.parse(url);
      _channel = WebSocketChannel.connect(uri);
      await _channel!.ready;

      AppLogger.i('Connected to signaling server at $url');

      _subscription = _channel!.stream.listen(
        (data) {
          try {
            final raw = data is String ? data : utf8.decode(data as List<int>);
            if (raw.length > AppConstants.maxSignalingPayloadBytes) {
              AppLogger.w(
                'Client received oversized signaling payload (${raw.length} bytes), ignoring.',
              );
              return;
            }
            final msg = SignalingMessage.fromJsonString(raw);
            _messageController.add(msg);
          } catch (e) {
            AppLogger.e(
              'Failed to parse incoming client signaling message: $e',
            );
          }
        },
        onDone: () {
          AppLogger.w('Signaling client stream closed.');
          _cleanUp();
        },
        onError: (e) {
          AppLogger.e('Signaling client stream error: $e');
          _cleanUp();
        },
      );
    } catch (e) {
      AppLogger.e('SignalingClient failed to connect to $url: $e');
      _cleanUp();
      rethrow;
    }
  }

  /// Sends a signaling message to the server.
  void send(SignalingMessage message) {
    if (_channel == null) {
      AppLogger.w('Cannot send signaling message: client not connected.');
      return;
    }
    try {
      _channel!.sink.add(message.toJsonString());
    } catch (e) {
      AppLogger.e('Failed to send message via SignalingClient: $e');
    }
  }

  void _cleanUp() {
    _subscription?.cancel();
    _subscription = null;
    _channel = null;
  }

  /// Disconnects from the signaling server.
  Future<void> disconnect() async {
    if (_channel != null) {
      try {
        await _channel!.sink.close();
      } catch (_) {}
      _cleanUp();
    }
  }

  Future<void> dispose() async {
    await disconnect();
    await _messageController.close();
  }
}
