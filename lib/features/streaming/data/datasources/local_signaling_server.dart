import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/signaling_message.dart';

/// Embedded Local Signaling Server running on Android Edge Node (NFR-04).
/// Provides HTTP GET /status and WebSocket GET /ws/signaling for pure LAN P2P handshake.
@lazySingleton
class LocalSignalingServer {
  HttpServer? _server;
  final Set<WebSocketChannel> _connectedClients = {};
  final StreamController<SignalingMessage> _incomingMessagesController =
      StreamController<SignalingMessage>.broadcast();

  bool get isRunning => _server != null;
  int get port => _server?.port ?? AppConstants.defaultSignalingPort;
  int get connectedClientsCount => _connectedClients.length;
  Stream<SignalingMessage> get onMessage => _incomingMessagesController.stream;

  /// Starts the embedded HTTP/WebSocket server.
  Future<void> start({int port = AppConstants.defaultSignalingPort}) async {
    if (_server != null) {
      AppLogger.w(
        'LocalSignalingServer already running on port ${_server!.port}',
      );
      return;
    }

    final router = Router();

    // Health and telemetry status endpoint with CORS support
    const corsHeaders = {
      'content-type': 'application/json',
      'access-control-allow-origin': '*',
      'access-control-allow-methods': 'GET, OPTIONS',
      'access-control-allow-headers': 'Origin, Content-Type, Accept',
    };

    router.get('/status', (Request request) {
      final body = jsonEncode({
        'status': 'ONLINE',
        'role': 'edgeNode',
        'version': AppConstants.appVersion,
        'clientsConnected': _connectedClients.length,
        'timestamp': DateTime.now().toIso8601String(),
      });
      return Response.ok(body, headers: corsHeaders);
    });

    router.options('/status', (Request request) {
      return Response.ok('', headers: corsHeaders);
    });

    // WebSocket P2P signaling endpoint
    final wsHandler = webSocketHandler((
      WebSocketChannel channel,
      String? protocol,
    ) {
      if (_connectedClients.length >= AppConstants.maxSignalingClients) {
        AppLogger.w('Signaling server rejected client: max capacity reached (${AppConstants.maxSignalingClients})');
        channel.sink.close(1008, 'Max signaling clients reached');
        return;
      }

      _connectedClients.add(channel);
      AppLogger.i(
        'Client connected to signaling WebSocket. Total: ${_connectedClients.length}',
      );

      channel.stream.listen(
        (data) {
          try {
            final raw = data is String ? data : utf8.decode(data as List<int>);
            if (raw.length > AppConstants.maxSignalingPayloadBytes) {
              AppLogger.w(
                'Rejecting oversized signaling payload: ${raw.length} bytes',
              );
              return;
            }
            final msg = SignalingMessage.fromJsonString(raw);
            _incomingMessagesController.add(msg);

            // Forward message to peer clients
            _broadcastToOthers(channel, raw);
          } catch (e) {
            AppLogger.e('Error parsing incoming signaling message: $e');
          }
        },
        onDone: () {
          _connectedClients.remove(channel);
          AppLogger.i(
            'Signaling client disconnected. Remaining: ${_connectedClients.length}',
          );
        },
        onError: (e) {
          _connectedClients.remove(channel);
          AppLogger.e('Signaling client error: $e');
        },
      );
    });

    router.get('/ws/signaling', wsHandler);

    final handler = const Pipeline()
        .addMiddleware(logRequests())
        .addHandler(router.call);

    _server = await shelf_io.serve(handler, InternetAddress.anyIPv4, port);
    AppLogger.i(
      'LocalSignalingServer active on http://${_server!.address.address}:${_server!.port}',
    );
  }

  /// Sends a signaling message to all connected WebSocket clients.
  void send(SignalingMessage message) {
    final payload = message.toJsonString();
    for (final client in _connectedClients) {
      try {
        client.sink.add(payload);
      } catch (e) {
        AppLogger.e('Failed to send signaling message to client: $e');
      }
    }
  }

  void _broadcastToOthers(WebSocketChannel sender, String payload) {
    for (final client in _connectedClients) {
      if (client != sender) {
        try {
          client.sink.add(payload);
        } catch (e) {
          AppLogger.e('Failed to forward signaling message: $e');
        }
      }
    }
  }

  /// Stops the signaling server and closes all active channels.
  Future<void> stop() async {
    final clients = _connectedClients.toList();
    for (final client in clients) {
      try {
        await client.sink.close();
      } catch (_) {}
    }
    _connectedClients.clear();

    if (_server != null) {
      await _server!.close(force: true);
      _server = null;
      AppLogger.i('LocalSignalingServer stopped.');
    }
  }

  Future<void> dispose() async {
    await stop();
    await _incomingMessagesController.close();
  }
}
