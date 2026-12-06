import '../entities/discovered_node.dart';

/// Contract for peer node discovery (mDNS / BLE / manual fallback).
abstract class IDiscoveryRepository {
  Future<void> startAdvertising({required String nodeId, required int port});
  Future<void> stopAdvertising();
  Stream<List<DiscoveredNode>> discoverNodes();
  Future<void> stopDiscovery();
  Future<void> sendDiscoveryProbe();
}

typedef DiscoveryRepository = IDiscoveryRepository;
