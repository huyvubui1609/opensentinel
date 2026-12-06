import 'dart:convert';
import 'dart:typed_data';

import 'package:nsd/nsd.dart';

import '../../domain/entities/discovered_node.dart';

/// Helper for parsing and serializing discovery payloads across mDNS and UDP Broadcast (Task 2.1).
class DiscoveryNodeParser {
  const DiscoveryNodeParser._();

  /// Maps an NSD [Service] into a domain [DiscoveredNode].
  static DiscoveredNode? fromMdnsService(Service service) {
    final rawName = service.name ?? 'Unknown Sentinel';
    final host = _resolveHost(service);
    if (host == null || host.isEmpty) return null;

    final rawPort = service.port ?? 8888;
    final port = (rawPort >= 1 && rawPort <= 65535) ? rawPort : 8888;
    final txt = service.txt;

    String nodeId = rawName;
    String displayName = rawName;

    if (txt != null) {
      final idBytes = txt['id'];
      if (idBytes != null && idBytes.isNotEmpty) {
        nodeId = utf8.decode(idBytes, allowMalformed: true);
      }
      final nameBytes = txt['name'];
      if (nameBytes != null && nameBytes.isNotEmpty) {
        displayName = utf8.decode(nameBytes, allowMalformed: true);
      }
    }

    // If ID was not explicit in TXT, extract from name pattern "OpenSentinel-<id>"
    if (nodeId == rawName && rawName.startsWith('OpenSentinel-')) {
      nodeId = rawName.replaceFirst('OpenSentinel-', '');
    }

    return DiscoveredNode(
      id: nodeId,
      name: displayName,
      host: host,
      port: port,
      protocol: DiscoveryProtocol.mdns,
      isOnline: true,
      lastSeen: DateTime.now(),
    );
  }

  /// Maps a UDP Broadcast JSON beacon into a [DiscoveredNode].
  static DiscoveredNode? fromUdpBeacon(
    Map<String, dynamic> json,
    String senderIp,
  ) {
    final type = json['type'] as String?;
    if (type != 'SENTINEL_BEACON' && type != 'SENTINEL_BEACON_REPLY') {
      return null;
    }

    final id = json['id'] as String?;
    if (id == null || id.isEmpty) return null;

    final name = json['name'] as String? ?? 'OpenSentinel-$id';
    final rawPort = json['port'] is int ? json['port'] as int : 8888;
    final port = (rawPort >= 1 && rawPort <= 65535) ? rawPort : 8888;

    return DiscoveredNode(
      id: id,
      name: name,
      host: senderIp,
      port: port,
      protocol: DiscoveryProtocol.udpBroadcast,
      isOnline: true,
      lastSeen: DateTime.now(),
    );
  }

  /// Creates a UDP broadcast beacon payload map.
  static Map<String, dynamic> createUdpBeacon({
    required String nodeId,
    required int port,
    bool isReply = false,
  }) {
    return {
      'type': isReply ? 'SENTINEL_BEACON_REPLY' : 'SENTINEL_BEACON',
      'id': nodeId,
      'name': 'OpenSentinel-$nodeId',
      'port': port,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  static String? _resolveHost(Service service) {
    if (service.addresses != null && service.addresses!.isNotEmpty) {
      for (final addr in service.addresses!) {
        // Prefer IPv4 for local LAN streaming
        if (addr.type.name == 'IPv4') {
          return addr.address;
        }
      }
      return service.addresses!.first.address;
    }
    return service.host;
  }

  /// Constructs mDNS TXT record map for service advertising.
  static Map<String, Uint8List?> buildTxtRecord({
    required String nodeId,
    required int port,
  }) {
    return {
      'id': Uint8List.fromList(utf8.encode(nodeId)),
      'name': Uint8List.fromList(utf8.encode('OpenSentinel-$nodeId')),
      'port': Uint8List.fromList(utf8.encode('$port')),
    };
  }
}
