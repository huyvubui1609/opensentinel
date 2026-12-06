import 'package:equatable/equatable.dart';

enum DiscoveryProtocol { mdns, ble, manual }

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
