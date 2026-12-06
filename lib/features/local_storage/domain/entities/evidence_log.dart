import 'package:equatable/equatable.dart';

/// Domain Entity representing a captured surveillance evidence file (Task 3.2 & 3.3).
class EvidenceLog extends Equatable {
  final String id;
  final String nodeId;
  final DateTime timestamp;
  final String filePath;
  final int fileSize;
  final String mediaType; // 'SNAPSHOT' | 'VIDEO'
  final String? sha256Hash;
  final bool isSynced;

  const EvidenceLog({
    required this.id,
    required this.nodeId,
    required this.timestamp,
    required this.filePath,
    this.fileSize = 0,
    required this.mediaType,
    this.sha256Hash,
    this.isSynced = false,
  });

  // Backward compatibility getters
  String get incidentId => id;
  String get type => mediaType;
  String get eventType => mediaType;
  int get durationSeconds => 0;
  String? get notes => sha256Hash != null ? 'SHA256: $sha256Hash' : null;

  EvidenceLog copyWith({
    String? id,
    String? nodeId,
    DateTime? timestamp,
    String? filePath,
    int? fileSize,
    String? mediaType,
    String? sha256Hash,
    bool? isSynced,
  }) {
    return EvidenceLog(
      id: id ?? this.id,
      nodeId: nodeId ?? this.nodeId,
      timestamp: timestamp ?? this.timestamp,
      filePath: filePath ?? this.filePath,
      fileSize: fileSize ?? this.fileSize,
      mediaType: mediaType ?? this.mediaType,
      sha256Hash: sha256Hash ?? this.sha256Hash,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  @override
  List<Object?> get props => [
    id,
    nodeId,
    timestamp,
    filePath,
    fileSize,
    mediaType,
    sha256Hash,
    isSynced,
  ];
}
