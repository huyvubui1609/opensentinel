import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:opensentinel/features/discovery/domain/entities/discovered_node.dart';
import 'package:opensentinel/features/discovery/domain/usecases/scan_network_nodes_use_case.dart';
import 'package:opensentinel/features/discovery/presentation/bloc/discovery_bloc.dart';
import 'package:opensentinel/features/discovery/presentation/bloc/discovery_event.dart';
import 'package:opensentinel/features/discovery/presentation/bloc/discovery_state.dart';

class MockScanNetworkNodesUseCase extends Mock
    implements ScanNetworkNodesUseCase {}

void main() {
  late MockScanNetworkNodesUseCase mockScanUseCase;
  late StreamController<List<DiscoveredNode>> nodesStreamController;
  late DiscoveryBloc bloc;

  final sampleNode = DiscoveredNode(
    id: 'edge-cam-01',
    name: 'Front Porch Sentinel',
    host: '192.168.1.105',
    port: 8888,
    protocol: DiscoveryProtocol.mdns,
    isOnline: true,
    lastSeen: DateTime.now(),
  );

  setUp(() {
    mockScanUseCase = MockScanNetworkNodesUseCase();
    nodesStreamController = StreamController<List<DiscoveredNode>>.broadcast();

    when(() => mockScanUseCase.execute()).thenAnswer(
      (_) => nodesStreamController.stream,
    );
    when(() => mockScanUseCase.stop()).thenAnswer((_) async {});
    when(() => mockScanUseCase.probe()).thenAnswer((_) async {});

    bloc = DiscoveryBloc(mockScanUseCase);
  });

  tearDown(() async {
    await bloc.close();
    await nodesStreamController.close();
  });

  group('DiscoveryBloc Tests', () {
    test('initial state is DiscoveryInitial', () {
      expect(bloc.state, isA<DiscoveryInitial>());
      expect(bloc.state.nodes, isEmpty);
    });

    test('StartDiscovery emits DiscoveryScanning and updates nodes from stream',
        () async {
      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<DiscoveryScanning>().having((s) => s.nodes, 'nodes', isEmpty),
          isA<DiscoveryScanning>().having(
            (s) => s.nodes.length,
            'nodes length',
            1,
          ),
        ]),
      );

      bloc.add(const StartDiscovery());
      await pumpEventQueue();

      nodesStreamController.add([sampleNode]);
    });

    test('DiscoveryProbeRequested delegates to useCase.probe', () async {
      bloc.add(const DiscoveryProbeRequested());
      await pumpEventQueue();

      verify(() => mockScanUseCase.probe()).called(1);
    });

    test('StopDiscovery stops scanning and emits DiscoveryInitial', () async {
      bloc.add(const StartDiscovery());
      await pumpEventQueue();

      bloc.add(const StopDiscovery());
      await pumpEventQueue();

      verify(() => mockScanUseCase.stop()).called(greaterThanOrEqualTo(1));
      expect(bloc.state, isA<DiscoveryInitial>());
    });

    test('emits DiscoveryFailure when starting discovery throws', () async {
      when(() => mockScanUseCase.execute()).thenThrow(Exception('Socket error'));

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<DiscoveryScanning>(),
          isA<DiscoveryFailure>().having(
            (s) => s.errorMessage,
            'errorMessage',
            contains('Socket error'),
          ),
        ]),
      );

      bloc.add(const StartDiscovery());
    });
  });
}
