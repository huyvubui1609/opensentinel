import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opensentinel/features/streaming/data/datasources/local_signaling_server.dart';
import 'package:opensentinel/features/streaming/domain/entities/signaling_message.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

void main() {
  late LocalSignalingServer server;
  const testPort = 18888;

  setUp(() {
    server = LocalSignalingServer();
  });

  tearDown(() async {
    await server.stop();
  });

  group('LocalSignalingServer Tests', () {
    test('starts and responds to HTTP GET /status with CORS headers', () async {
      await server.start(port: testPort);
      expect(server.isRunning, isTrue);
      expect(server.port, testPort);

      final client = HttpClient();
      final request = await client.get('127.0.0.1', testPort, '/status');
      final response = await request.close();

      expect(response.statusCode, HttpStatus.ok);
      expect(response.headers.contentType?.mimeType, 'application/json');
      expect(response.headers.value('access-control-allow-origin'), '*');

      final body = await response.transform(utf8.decoder).join();
      final data = jsonDecode(body) as Map<String, dynamic>;

      expect(data['status'], 'ONLINE');
      expect(data['role'], 'edgeNode');
      client.close();
    });

    test('responds to HTTP OPTIONS /status for browser preflight', () async {
      await server.start(port: testPort);
      final client = HttpClient();
      final request = await client.open('OPTIONS', '127.0.0.1', testPort, '/status');
      final response = await request.close();

      expect(response.statusCode, HttpStatus.ok);
      expect(response.headers.value('access-control-allow-origin'), '*');
      expect(response.headers.value('access-control-allow-methods'), contains('GET'));
      client.close();
    });

    test(
      'accepts WebSocket connections and exchanges signaling messages',
      () async {
        await server.start(port: testPort);

        final wsUri = Uri.parse('ws://127.0.0.1:$testPort/ws/signaling');
        final clientChannel = WebSocketChannel.connect(wsUri);
        await clientChannel.ready;

        final serverMessageFuture = server.onMessage.first;

        final offer = SignalingMessage.offer(
          sdp: 'mock-sdp-offer',
          senderId: 'client-1',
        );
        clientChannel.sink.add(offer.toJsonString());

        final receivedByServer = await serverMessageFuture.timeout(
          const Duration(seconds: 3),
        );
        expect(receivedByServer.type, 'offer');
        expect(receivedByServer.sdp, 'mock-sdp-offer');

        // Test server to client broadcast
        final clientReceiveFuture = clientChannel.stream.first;
        final answer = SignalingMessage.answer(
          sdp: 'mock-sdp-answer',
          senderId: 'edge-server',
        );
        server.send(answer);

        final receivedByClientRaw = await clientReceiveFuture.timeout(
          const Duration(seconds: 3),
        );
        final receivedByClient = SignalingMessage.fromJsonString(
          receivedByClientRaw as String,
        );

        expect(receivedByClient.type, 'answer');
        expect(receivedByClient.sdp, 'mock-sdp-answer');

        await clientChannel.sink.close();
      },
    );
  });
}
