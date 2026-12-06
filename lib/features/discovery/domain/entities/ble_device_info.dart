import 'package:equatable/equatable.dart';
import '../services/ble_distance_estimator.dart';

/// Represents a Bluetooth Low Energy peripheral discovered during proximity scanning (Task 3.1).
class BleDeviceInfo extends Equatable {
  final String id;
  final String name;
  final int rssi;
  final List<String> serviceUuids;
  final DateTime lastSeen;
  final bool isTrusted;

  const BleDeviceInfo({
    required this.id,
    required this.name,
    required this.rssi,
    this.serviceUuids = const [],
    required this.lastSeen,
    this.isTrusted = false,
  });

  /// Distance estimated using log-distance path loss.
  double get estimatedDistance => BleDistanceEstimator.estimateDistance(rssi: rssi);

  /// True if device is close enough for physical pairing (RSSI >= -65 dBm / < 2m).
  bool get isProximityEligible => BleDistanceEstimator.isWithinProximity(rssi: rssi);

  ProximityRange get proximityRange => BleDistanceEstimator.classifyRange(rssi);

  BleDeviceInfo copyWith({
    String? id,
    String? name,
    int? rssi,
    List<String>? serviceUuids,
    DateTime? lastSeen,
    bool? isTrusted,
  }) {
    return BleDeviceInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      rssi: rssi ?? this.rssi,
      serviceUuids: serviceUuids ?? this.serviceUuids,
      lastSeen: lastSeen ?? this.lastSeen,
      isTrusted: isTrusted ?? this.isTrusted,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    rssi,
    serviceUuids,
    lastSeen,
    isTrusted,
  ];
}
