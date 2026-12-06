import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/utils/app_logger.dart';
import '../../domain/usecases/scan_network_nodes_use_case.dart';
import 'discovery_event.dart';
import 'discovery_state.dart';

/// BLoC managing zero-config LAN discovery of Edge Nodes (Task 2.1).
@injectable
class DiscoveryBloc extends Bloc<DiscoveryEvent, DiscoveryState> {
  final ScanNetworkNodesUseCase _scanUseCase;
  StreamSubscription? _nodesSubscription;

  DiscoveryBloc(this._scanUseCase) : super(const DiscoveryInitial()) {
    on<StartDiscovery>(_onStartDiscovery);
    on<StopDiscovery>(_onStopDiscovery);
    on<DiscoveryProbeRequested>(_onProbeRequested);
    on<DiscoveredNodesUpdated>(_onNodesUpdated);
  }

  Future<void> _onStartDiscovery(
    StartDiscovery event,
    Emitter<DiscoveryState> emit,
  ) async {
    emit(DiscoveryScanning(state.nodes));
    await _nodesSubscription?.cancel();

    try {
      _nodesSubscription = _scanUseCase.execute().listen(
        (nodes) {
          add(DiscoveredNodesUpdated(nodes));
        },
        onError: (e) {
          AppLogger.e('Discovery stream error: $e');
        },
      );
    } catch (e) {
      emit(DiscoveryFailure('Failed to start discovery: $e', nodes: state.nodes));
    }
  }

  Future<void> _onStopDiscovery(
    StopDiscovery event,
    Emitter<DiscoveryState> emit,
  ) async {
    await _nodesSubscription?.cancel();
    _nodesSubscription = null;
    await _scanUseCase.stop();
    emit(const DiscoveryInitial());
  }

  Future<void> _onProbeRequested(
    DiscoveryProbeRequested event,
    Emitter<DiscoveryState> emit,
  ) async {
    await _scanUseCase.probe();
  }

  void _onNodesUpdated(
    DiscoveredNodesUpdated event,
    Emitter<DiscoveryState> emit,
  ) {
    emit(DiscoveryScanning(event.nodes));
  }

  @override
  Future<void> close() async {
    await _nodesSubscription?.cancel();
    await _scanUseCase.stop();
    return super.close();
  }
}
