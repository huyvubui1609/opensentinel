import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:opensentinel/core/network/network_info.dart';
import 'package:opensentinel/features/discovery/domain/usecases/advertise_service_use_case.dart';
import 'package:opensentinel/features/streaming/domain/entities/stream_session.dart';
import 'package:opensentinel/features/streaming/domain/entities/stream_telemetry.dart';
import 'package:opensentinel/features/streaming/domain/repositories/streaming_repository.dart';
import 'package:opensentinel/features/streaming/domain/usecases/connect_to_peer_use_case.dart';
import 'package:opensentinel/features/streaming/domain/usecases/start_broadcasting_use_case.dart';
import 'package:opensentinel/features/streaming/domain/usecases/stop_streaming_use_case.dart';
import 'package:opensentinel/features/streaming/presentation/bloc/streaming_bloc.dart';
import 'package:opensentinel/features/streaming/presentation/bloc/streaming_event.dart';
import 'package:opensentinel/features/streaming/presentation/bloc/streaming_state.dart';
import 'package:opensentinel/features/telemetry/data/datasources/edge_node_telemetry_service.dart';

class MockIWebRtcRepository extends Mock implements IWebRtcRepository {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

class MockRTCVideoRenderer extends Mock implements RTCVideoRenderer {}

class MockAdvertiseServiceUseCase extends Mock implements AdvertiseServiceUseCase {}

class MockEdgeNodeTelemetryService extends Mock implements EdgeNodeTelemetryService {}

void main() {
  late MockIWebRtcRepository mockRepo;
  late MockNetworkInfo mockNetworkInfo;
  late MockAdvertiseServiceUseCase mockAdvertiseUseCase;
  late MockEdgeNodeTelemetryService mockEdgeTelemetryService;
  late StartBroadcastingUseCase startBroadcastingUseCase;
  late ConnectToPeerUseCase connectToPeerUseCase;
  late StopStreamingUseCase stopStreamingUseCase;
  late StreamController<StreamSession> sessionStreamController;
  late StreamController<StreamTelemetry> telemetryStreamController;
  late StreamingBloc bloc;

  setUp(() {
    mockRepo = MockIWebRtcRepository();
    mockNetworkInfo = MockNetworkInfo();
    mockAdvertiseUseCase = MockAdvertiseServiceUseCase();
    mockEdgeTelemetryService = MockEdgeNodeTelemetryService();
    final mockRenderer = MockRTCVideoRenderer();
    when(() => mockRepo.localRenderer).thenReturn(mockRenderer);
    when(() => mockRepo.remoteRenderer).thenReturn(mockRenderer);
    startBroadcastingUseCase = StartBroadcastingUseCase(mockRepo);
    connectToPeerUseCase = ConnectToPeerUseCase(mockRepo);
    stopStreamingUseCase = StopStreamingUseCase(mockRepo);

    sessionStreamController = StreamController<StreamSession>.broadcast();
    telemetryStreamController = StreamController<StreamTelemetry>.broadcast();

    when(
      () => mockRepo.sessionStateStream,
    ).thenAnswer((_) => sessionStreamController.stream);
    when(
      () => mockRepo.telemetryStream,
    ).thenAnswer((_) => telemetryStreamController.stream);
    when(() => mockRepo.initialize()).thenAnswer((_) async {});
    when(
      () => mockNetworkInfo.getLocalIpAddress(),
    ).thenAnswer((_) async => '192.168.1.150');
    when(
      () => mockAdvertiseUseCase.execute(
        nodeId: any(named: 'nodeId'),
        port: any(named: 'port'),
      ),
    ).thenAnswer((_) async {});
    when(() => mockAdvertiseUseCase.stop()).thenAnswer((_) async {});
    when(
      () => mockEdgeTelemetryService.start(nodeId: any(named: 'nodeId')),
    ).thenReturn(null);
    when(() => mockEdgeTelemetryService.stop()).thenReturn(null);

    bloc = StreamingBloc(
      repository: mockRepo,
      startBroadcastingUseCase: startBroadcastingUseCase,
      connectToPeerUseCase: connectToPeerUseCase,
      stopStreamingUseCase: stopStreamingUseCase,
      networkInfo: mockNetworkInfo,
      advertiseUseCase: mockAdvertiseUseCase,
      edgeTelemetryService: mockEdgeTelemetryService,
    );
  });

  tearDown(() async {
    await bloc.close();
    await sessionStreamController.close();
    await telemetryStreamController.close();
  });

  group('StreamingBloc Tests', () {
    test('initial state is StreamingInitial', () {
      expect(bloc.state, isA<StreamingInitial>());
    });

    test(
      'StartBroadcastingRequested initializes repo and emits SignalingWaiting',
      () async {
        when(
          () => mockRepo.startBroadcasting(port: any(named: 'port')),
        ).thenAnswer((_) async {});

        bloc.add(const StartBroadcastingRequested(port: 8888));

        await expectLater(
          bloc.stream,
          emitsInOrder([
            predicate<StreamingState>((state) {
              return state is SignalingWaiting &&
                  state.port == 8888 &&
                  state.localIp == '192.168.1.150';
            }),
          ]),
        );

        verify(() => mockRepo.initialize()).called(1);
        verify(() => mockRepo.startBroadcasting(port: 8888)).called(1);
      },
    );

    test(
      'ConnectToPeerRequested emits Connecting then ConnectedLive',
      () async {
        const targetUrl = 'ws://192.168.1.100:8888/ws/signaling';
        when(
          () => mockRepo.connectToPeer(signalingUrl: targetUrl),
        ).thenAnswer((_) async {});

        bloc.add(const ConnectToPeerRequested(signalingUrl: targetUrl));

        await expectLater(
          bloc.stream,
          emitsInOrder([
            predicate<StreamingState>(
              (state) => state is Connecting && state.signalingUrl == targetUrl,
            ),
            predicate<StreamingState>(
              (state) => state is ConnectedLive && state.peerId == targetUrl,
            ),
          ]),
        );

        verify(() => mockRepo.connectToPeer(signalingUrl: targetUrl)).called(1);
      },
    );

    test(
      'StopStreamRequested stops stream and resets to StreamingInitial',
      () async {
        when(() => mockRepo.stopStream()).thenAnswer((_) async {});

        bloc.add(const StopStreamRequested());

        await expectLater(bloc.stream, emitsInOrder([isA<StreamingInitial>()]));

        verify(() => mockRepo.stopStream()).called(1);
      },
    );

    test(
      'TelemetryUpdated updates metrics when in ConnectedLive state',
      () async {
        const targetUrl = 'ws://192.168.1.100:8888/ws/signaling';
        when(
          () => mockRepo.connectToPeer(signalingUrl: targetUrl),
        ).thenAnswer((_) async {});

        bloc.add(const ConnectToPeerRequested(signalingUrl: targetUrl));
        await pumpEventQueue();

        final newTelemetry = StreamTelemetry(
          fps: 29.5,
          rttMs: 82,
          bitrateKbps: 1850,
          packetLossPercent: 0.2,
          timestamp: DateTime.now(),
        );

        bloc.add(TelemetryUpdated(newTelemetry));

        await expectLater(
          bloc.stream,
          emits(
            predicate<StreamingState>((state) {
              if (state is! ConnectedLive) return false;
              return state.telemetry.fps == 29.5 &&
                  state.telemetry.rttMs == 82 &&
                  state.telemetry.bitrateKbps == 1850;
            }),
          ),
        );
      },
    );
  });
}
