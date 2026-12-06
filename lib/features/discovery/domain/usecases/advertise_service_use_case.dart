import 'package:injectable/injectable.dart';

import '../repositories/discovery_repository.dart';

/// Use case for advertising the Edge Node on local network via mDNS and UDP beacon (Task 2.1).
@lazySingleton
class AdvertiseServiceUseCase {
  final IDiscoveryRepository _repository;

  const AdvertiseServiceUseCase(this._repository);

  Future<void> execute({required String nodeId, required int port}) =>
      _repository.startAdvertising(nodeId: nodeId, port: port);

  Future<void> stop() => _repository.stopAdvertising();
}
