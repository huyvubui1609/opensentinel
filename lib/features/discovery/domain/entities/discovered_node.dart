import 'package:equatable/equatable.dart';

enum DiscoveryProtocol { mdns, ble, manual, udpBroadcast }

/// Domain entity representing a discovered peer node on the local network (NFR-06).
class DiscoveredNode extends Equatable {
  final String id;
  final String name;
  final String host;
  final int port;
  final DiscoveryProtocol protocol;
  final bool isOnline;
  final DateTime lastSeen;

  const DiscoveredNode({
    required this.id,
    required this.name,
    required this.host,
    required this.port,
    required this.protocol,
    required this.isOnline,
    required this.lastSeen,
  });

  DiscoveredNode copyWith({
    String? id,
    String? name,
    String? host,
    int? port,
    DiscoveryProtocol? protocol,
    bool? isOnline,
    DateTime? lastSeen,
  }) {
    return DiscoveredNode(
      id: id ?? this.id,
      name: name ?? this.name,
      host: host ?? this.host,
      port: port ?? this.port,
      protocol: protocol ?? this.protocol,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    host,
    port,
    protocol,
    isOnline,
    lastSeen,
  ];
}
