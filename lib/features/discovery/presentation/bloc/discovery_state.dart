import 'package:equatable/equatable.dart';

import '../../domain/entities/discovered_node.dart';

abstract class DiscoveryState extends Equatable {
  final List<DiscoveredNode> nodes;

  const DiscoveryState({this.nodes = const []});

  @override
  List<Object?> get props => [nodes];
}

class DiscoveryInitial extends DiscoveryState {
  const DiscoveryInitial() : super(nodes: const []);
}

class DiscoveryScanning extends DiscoveryState {
  const DiscoveryScanning(List<DiscoveredNode> nodes) : super(nodes: nodes);
}

class DiscoveryFailure extends DiscoveryState {
  final String errorMessage;

  const DiscoveryFailure(this.errorMessage, {super.nodes = const []});

  @override
  List<Object?> get props => [errorMessage, nodes];
}
