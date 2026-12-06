import 'package:equatable/equatable.dart';

/// Domain Entity representing an authenticated Edge Node (Task 3.1 & 3.3).
class TrustedNode extends Equatable {
  final String id;
  final String deviceId;
  final String nodeName;
  final String? ipAddress;
  final String role; // 'edgeNode' | 'commandCenter' | 'fieldMonitor'
  final DateTime lastSeenAt;
  final bool isAuthorized;

  const TrustedNode({
    required this.id,
    required this.deviceId,
    required this.nodeName,
    this.ipAddress,
    this.role = 'edgeNode',
    required this.lastSeenAt,
    this.isAuthorized = true,
  });

  // Backward-compatible getters
  String get name => nodeName;
  String? get macAddress => deviceId;
  String? get lastIp => ipAddress;
  DateTime get createdAt => lastSeenAt;

  TrustedNode copyWith({
    String? id,
    String? deviceId,
    String? nodeName,
    String? ipAddress,
    String? role,
    DateTime? lastSeenAt,
    bool? isAuthorized,
  }) {
    return TrustedNode(
      id: id ?? this.id,
      deviceId: deviceId ?? this.deviceId,
      nodeName: nodeName ?? this.nodeName,
      ipAddress: ipAddress ?? this.ipAddress,
      role: role ?? this.role,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      isAuthorized: isAuthorized ?? this.isAuthorized,
    );
  }

  @override
  List<Object?> get props => [
    id,
    deviceId,
    nodeName,
    ipAddress,
    role,
    lastSeenAt,
    isAuthorized,
  ];
}
