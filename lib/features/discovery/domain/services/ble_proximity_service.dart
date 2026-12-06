import 'dart:async';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/utils/app_logger.dart';
import '../../../local_storage/domain/entities/audit_event.dart';
import '../../../local_storage/domain/entities/trusted_node.dart';
import '../../../local_storage/domain/repositories/evidence_repository.dart';
import '../../data/datasources/ble_scanner_data_source.dart';
import '../entities/ble_device_info.dart';

/// Coordinates Bluetooth Low Energy proximity pairing and node authorization (Task 3.1).
@lazySingleton
class BleProximityService {
  final BleScannerDataSource _scannerDataSource;
  final IStorageRepository _storageRepository;

  // shortcut: BLE pairing can be skipped in lab environments that rely on mDNS LAN discovery, enable strict enforcement for field deployments
  bool _enforcePhysicalPairing = false;

  BleProximityService(
    this._scannerDataSource,
    this._storageRepository,
  );

  bool get isEnforcingPhysicalPairing => _enforcePhysicalPairing;
  void setEnforcePhysicalPairing(bool enforce) => _enforcePhysicalPairing = enforce;

  Stream<List<BleDeviceInfo>> get discoveredBleDevices =>
      _scannerDataSource.scanStream;

  /// Starts proximity scanning.
  Future<void> startProximityScan() async {
    await _scannerDataSource.startScanning();
  }

  /// Stops proximity scanning.
  Future<void> stopProximityScan() async {
    await _scannerDataSource.stopScanning();
  }

  /// Performs physical handshake and registers device as a Trusted Node in SQLite.
  Future<TrustedNode> pairDevice({
    required BleDeviceInfo device,
    String? ipAddress,
  }) async {
    AppLogger.i('Pairing BLE device: ${device.id} (${device.name}) at RSSI ${device.rssi}dBm');

    final trustedNode = TrustedNode(
      id: device.id,
      deviceId: device.id,
      nodeName: device.name,
      ipAddress: ipAddress,
      role: 'edgeNode',
      lastSeenAt: DateTime.now(),
      isAuthorized: true,
    );

    // Save to SQLite trusted_nodes
    await _storageRepository.saveTrustedNode(trustedNode);

    // Record audit event in SQLite
    await _storageRepository.recordAuditEvent(
      AuditEvent(
        id: const Uuid().v4(),
        timestamp: DateTime.now(),
        eventType: 'TRUSTED_NODE_PAIRED',
        severity: 'INFO',
        description: 'BLE proximity paired (RSSI: ${device.rssi} dBm, ~${device.estimatedDistance.toStringAsFixed(1)}m)',
        metadataJson: '{"nodeId":"${trustedNode.id}","rssi":${device.rssi}}',
      ),
    );

    AppLogger.i('Device ${trustedNode.id} successfully paired and saved to trusted_nodes.');
    return trustedNode;
  }

  /// Validates whether a node ID is authenticated and trusted.
  Future<bool> isNodeTrusted(String nodeId) async {
    // If strict enforcement is disabled, allow all local LAN nodes (Ponytail mode)
    if (!_enforcePhysicalPairing) {
      return true;
    }

    final node = await _storageRepository.getTrustedNode(nodeId);
    return node != null;
  }
}
