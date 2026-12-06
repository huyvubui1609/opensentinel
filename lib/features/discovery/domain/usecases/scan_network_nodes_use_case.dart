import 'package:injectable/injectable.dart';

import '../entities/discovered_node.dart';
import '../repositories/discovery_repository.dart';

/// Use case for scanning and discovering Edge Nodes in LAN (Task 2.1 - Objective O2 < 3s).
@lazySingleton
class ScanNetworkNodesUseCase {
  final IDiscoveryRepository _repository;

  const ScanNetworkNodesUseCase(this._repository);

  Stream<List<DiscoveredNode>> execute() => _repository.discoverNodes();

  Future<void> stop() => _repository.stopDiscovery();

  Future<void> probe() => _repository.sendDiscoveryProbe();
}
