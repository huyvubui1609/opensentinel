import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:injectable/injectable.dart';
import 'package:win_ble/win_ble.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/ble_device_info.dart';

/// Central Bluetooth Low Energy Scanner (Windows & Desktop) (Task 3.1).
@lazySingleton
class BleScannerDataSource {
  final StreamController<List<BleDeviceInfo>> _devicesController =
      StreamController<List<BleDeviceInfo>>.broadcast();

  final Map<String, BleDeviceInfo> _discoveredMap = {};
  StreamSubscription? _winBleSub;
  bool _isInitialized = false;
  bool _isScanning = false;

  Stream<List<BleDeviceInfo>> get scanStream => _devicesController.stream;
  bool get isScanning => _isScanning;

  /// Initializes the BLE hardware stack (Windows Desktop).
  Future<void> initialize() async {
    if (_isInitialized) return;

    if (!kIsWeb && Platform.isWindows) {
      try {
        await WinBle.initialize(
          serverPath: '', // Auto-resolves embedded server
          enableLog: false,
        );
        _isInitialized = true;
        AppLogger.i('WinBle initialized successfully.');
      } catch (e) {
        AppLogger.w('WinBle initialization notice: $e');
        // shortcut: Bluetooth hardware may be disabled or running in VM, fall back gracefully
      }
    } else {
      AppLogger.i('BleScannerDataSource: Platform is not Windows Desktop, using fallback scanner.');
    }
  }

  /// Starts scanning for OpenSentinel BLE peripherals advertising the sentinel UUID.
  Future<void> startScanning() async {
    if (_isScanning) return;
    await initialize();

    _isScanning = true;
    _discoveredMap.clear();

    if (!kIsWeb && Platform.isWindows) {
      try {
        WinBle.startScanning();
        _winBleSub = WinBle.scanStream.listen((BleDevice device) {
          _handleDiscoveredDevice(
            id: device.address,
            name: device.name.isNotEmpty ? device.name : 'Unknown BLE Node',
            rssi: int.tryParse(device.rssi) ?? -99,
            serviceUuids: List<String>.from(device.serviceUuids),
          );
        });
        AppLogger.i('WinBle scanning started.');
      } catch (e) {
        AppLogger.e('Failed to start WinBle scanning: $e');
        _isScanning = false;
      }
    }
  }

  void _handleDiscoveredDevice({
    required String id,
    required String name,
    required int rssi,
    required List<String> serviceUuids,
  }) {
    // Filter for OpenSentinel service or name prefix
    final normalizedTarget = AppConstants.bleServiceUuid.toLowerCase();
    final matchesUuid = serviceUuids.any(
      (uuid) => uuid.toLowerCase().contains(normalizedTarget),
    );
    final matchesName = name.toLowerCase().contains('sentinel') ||
        name.toLowerCase().contains('camera');

    // If it matches sentinel profile or has eligible name
    if (matchesUuid || matchesName) {
      final info = BleDeviceInfo(
        id: id,
        name: name,
        rssi: rssi,
        serviceUuids: serviceUuids,
        lastSeen: DateTime.now(),
      );
      _discoveredMap[id] = info;
      _devicesController.add(_discoveredMap.values.toList());
    }
  }

  /// Injects simulated BLE device for testing and simulation.
  void injectDiscoveredDevice(BleDeviceInfo device) {
    _discoveredMap[device.id] = device;
    _devicesController.add(_discoveredMap.values.toList());
  }

  /// Stops BLE scanning.
  Future<void> stopScanning() async {
    if (!_isScanning) return;
    _isScanning = false;
    await _winBleSub?.cancel();
    _winBleSub = null;

    if (!kIsWeb && Platform.isWindows) {
      try {
        WinBle.stopScanning();
        AppLogger.i('WinBle scanning stopped.');
      } catch (e) {
        AppLogger.w('WinBle stop scanning error: $e');
      }
    }
  }

  Future<void> dispose() async {
    await stopScanning();
    await _devicesController.close();
  }
}
