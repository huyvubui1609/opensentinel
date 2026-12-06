import 'package:equatable/equatable.dart';

import '../../domain/entities/discovered_node.dart';

abstract class DiscoveryEvent extends Equatable {
  const DiscoveryEvent();

  @override
  List<Object?> get props => [];
}

class StartDiscovery extends DiscoveryEvent {
  const StartDiscovery();
}

class StopDiscovery extends DiscoveryEvent {
  const StopDiscovery();
}

class DiscoveryProbeRequested extends DiscoveryEvent {
  const DiscoveryProbeRequested();
}

class DiscoveredNodesUpdated extends DiscoveryEvent {
  final List<DiscoveredNode> nodes;

  const DiscoveredNodesUpdated(this.nodes);

  @override
  List<Object?> get props => [nodes];
}
