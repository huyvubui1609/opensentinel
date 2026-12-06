import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:nsd/nsd.dart' as nsd;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/discovered_node.dart';
import '../../domain/repositories/discovery_repository.dart';
import '../datasources/discovery_node_parser.dart';

/// Concrete implementation of IDiscoveryRepository (Task 2.1 - Objective O2 < 3s).
/// Uses mDNS (nsd) with automatic UDP broadcast socket fallback.
@LazySingleton(as: IDiscoveryRepository)
class NsdDiscoveryRepositoryImpl implements IDiscoveryRepository {
  nsd.Registration? _registration;
  nsd.Discovery? _discovery;

  // UDP Fallback state
  RawDatagramSocket? _broadcastSocket;
  RawDatagramSocket? _scannerSocket;
  Timer? _beaconTimer;
  String? _advertisedNodeId;
  int? _advertisedPort;

  final Map<String, DiscoveredNode> _nodeMap = {};
  final StreamController<List<DiscoveredNode>> _nodesController =
      StreamController<List<DiscoveredNode>>.broadcast();

  @override
  Stream<List<DiscoveredNode>> discoverNodes() {
    _startDiscoveryEngine();
    return _nodesController.stream;
  }

  Future<void> _startDiscoveryEngine() async {
    _nodeMap.clear();
    _emitNodes();

    // 1. Start mDNS DNS-SD scanner via nsd
    try {
      AppLogger.i('mDNS: Starting discovery for ${AppConstants.discoveryServiceType}...');
      _discovery = await nsd.startDiscovery(
        AppConstants.discoveryServiceType,
        autoResolve: true,
        ipLookupType: nsd.IpLookupType.v4,
      );

      _discovery!.addServiceListener((service, status) {
        if (status == nsd.ServiceStatus.found) {
          final node = DiscoveryNodeParser.fromMdnsService(service);
          if (node != null) {
            _nodeMap[node.id] = node;
            _emitNodes();
            AppLogger.i('mDNS Discovered Edge Node: ${node.name} at ${node.host}:${node.port}');
          }
        } else if (status == nsd.ServiceStatus.lost) {
          final node = DiscoveryNodeParser.fromMdnsService(service);
          if (node != null && _nodeMap.containsKey(node.id)) {
            _nodeMap.remove(node.id);
            _emitNodes();
            AppLogger.i('mDNS Node Lost: ${node.name}');
          }
        }
      });
    } catch (e) {
      AppLogger.w('mDNS discovery failed to start: $e. Using UDP broadcast fallback.');
      // shortcut: fallback to UDP broadcast if OS mDNS fails, upgrade with BLE
    }

    // 2. Start UDP Broadcast Scanner Fallback (if not Web)
    if (!kIsWeb) {
      await _startUdpScanner();
    }
  }

  Future<void> _startUdpScanner() async {
    try {
      _scannerSocket?.close();
      _scannerSocket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        AppConstants.defaultUdpBroadcastPort,
        reuseAddress: true,
        reusePort: false,
      );
      _scannerSocket!.broadcastEnabled = true;

      _scannerSocket!.listen((event) {
        if (event == RawSocketEvent.read) {
          final datagram = _scannerSocket?.receive();
          if (datagram != null) {
            try {
              final payloadString = utf8.decode(datagram.data);
              final json = jsonDecode(payloadString) as Map<String, dynamic>;
              final node = DiscoveryNodeParser.fromUdpBeacon(
                json,
                datagram.address.address,
              );
              if (node != null) {
                // If not already discovered via mDNS, or update lastSeen
                final existing = _nodeMap[node.id];
                if (existing == null || existing.protocol != DiscoveryProtocol.mdns) {
                  _nodeMap[node.id] = node;
                  _emitNodes();
                  AppLogger.i('UDP Discovered Edge Node: ${node.name} at ${node.host}:${node.port}');
                }
              }
            } catch (_) {}
          }
        }
      });

      // Send initial active discovery probe
      await sendDiscoveryProbe();
    } catch (e) {
      AppLogger.w('UDP Scanner socket bind failed: $e');
    }
  }

  @override
  Future<void> sendDiscoveryProbe() async {
    if (kIsWeb || _scannerSocket == null) return;
    try {
      final probePayload = jsonEncode({'type': 'SENTINEL_DISCOVER'});
      final data = utf8.encode(probePayload);
      _scannerSocket?.send(
        data,
        InternetAddress(AppConstants.defaultBroadcastAddress),
        AppConstants.defaultUdpBroadcastPort,
      );
      AppLogger.i('UDP Discovery Probe broadcasted to 255.255.255.255:${AppConstants.defaultUdpBroadcastPort}');
    } catch (e) {
      AppLogger.w('Failed to broadcast UDP discovery probe: $e');
    }
  }

  @override
  Future<void> stopDiscovery() async {
    if (_discovery != null) {
      try {
        await nsd.stopDiscovery(_discovery!);
      } catch (_) {}
      _discovery = null;
    }

    _scannerSocket?.close();
    _scannerSocket = null;
    AppLogger.i('LAN Discovery scanner stopped.');
  }

  @override
  Future<void> startAdvertising({
    required String nodeId,
    required int port,
  }) async {
    await stopAdvertising();
    _advertisedNodeId = nodeId;
    _advertisedPort = port;

    // 1. Register mDNS service
    try {
      final service = nsd.Service(
        name: 'OpenSentinel-$nodeId',
        type: AppConstants.discoveryServiceType,
        port: port,
        txt: DiscoveryNodeParser.buildTxtRecord(nodeId: nodeId, port: port),
      );

      _registration = await nsd.register(service);
      AppLogger.i('mDNS Service Registered: OpenSentinel-$nodeId on port $port');
    } catch (e) {
      AppLogger.w('mDNS registration failed: $e. Operating with UDP broadcast beacon.');
      // shortcut: OS without mDNS advertiser support relies on UDP broadcast, upgrade with BLE Peripheral
    }

    // 2. Start UDP Broadcast Beacon Fallback (if not Web)
    if (!kIsWeb) {
      await _startUdpAdvertiser(nodeId: nodeId, port: port);
    }
  }

  Future<void> _startUdpAdvertiser({
    required String nodeId,
    required int port,
  }) async {
    try {
      _broadcastSocket = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        0,
      );
      _broadcastSocket!.broadcastEnabled = true;

      // Listen for incoming discovery probes
      _broadcastSocket!.listen((event) {
        if (event == RawSocketEvent.read) {
          final datagram = _broadcastSocket?.receive();
          if (datagram != null) {
            try {
              final text = utf8.decode(datagram.data);
              final json = jsonDecode(text) as Map<String, dynamic>;
              if (json['type'] == 'SENTINEL_DISCOVER') {
                _sendUdpBeacon(isReply: true, targetAddress: datagram.address);
              }
            } catch (_) {}
          }
        }
      });

      // Send periodic beacon every 2 seconds
      _beaconTimer?.cancel();
      _beaconTimer = Timer.periodic(AppConstants.heartbeatInterval, (_) {
        _sendUdpBeacon();
      });

      // Send first beacon immediately
      _sendUdpBeacon();
    } catch (e) {
      AppLogger.w('UDP Advertiser socket bind failed: $e');
    }
  }

  void _sendUdpBeacon({bool isReply = false, InternetAddress? targetAddress}) {
    if (_broadcastSocket == null || _advertisedNodeId == null || _advertisedPort == null) {
      return;
    }

    try {
      final payload = jsonEncode(
        DiscoveryNodeParser.createUdpBeacon(
          nodeId: _advertisedNodeId!,
          port: _advertisedPort!,
          isReply: isReply,
        ),
      );
      final data = utf8.encode(payload);
      final dest = targetAddress ?? InternetAddress(AppConstants.defaultBroadcastAddress);
      _broadcastSocket?.send(data, dest, AppConstants.defaultUdpBroadcastPort);
    } catch (_) {}
  }

  @override
  Future<void> stopAdvertising() async {
    _beaconTimer?.cancel();
    _beaconTimer = null;

    if (_registration != null) {
      try {
        await nsd.unregister(_registration!);
      } catch (_) {}
      _registration = null;
    }

    _broadcastSocket?.close();
    _broadcastSocket = null;
    _advertisedNodeId = null;
    _advertisedPort = null;
    AppLogger.i('LAN Discovery advertising stopped.');
  }

  void _emitNodes() {
    if (!_nodesController.isClosed) {
      _nodesController.add(List.unmodifiable(_nodeMap.values));
    }
  }
}
