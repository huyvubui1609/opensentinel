import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/network/network_info.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../discovery/domain/usecases/advertise_service_use_case.dart';
import '../../../telemetry/data/datasources/edge_node_telemetry_service.dart';
import '../../domain/entities/stream_telemetry.dart';
import '../../domain/repositories/streaming_repository.dart';
import '../../domain/usecases/connect_to_peer_use_case.dart';
import '../../domain/usecases/start_broadcasting_use_case.dart';
import '../../domain/usecases/stop_streaming_use_case.dart';
import 'streaming_event.dart';
import 'streaming_state.dart';

@injectable
class StreamingBloc extends Bloc<StreamingEvent, StreamingState> {
  final IWebRtcRepository _repository;
  final StartBroadcastingUseCase _startBroadcastingUseCase;
  final ConnectToPeerUseCase _connectToPeerUseCase;
  final StopStreamingUseCase _stopStreamingUseCase;
  final NetworkInfo _networkInfo;
  final AdvertiseServiceUseCase _advertiseUseCase;
  final EdgeNodeTelemetryService _edgeTelemetryService;

  StreamSubscription? _sessionSub;
  StreamSubscription? _telemetrySub;

  StreamingBloc({
    required IWebRtcRepository repository,
    required StartBroadcastingUseCase startBroadcastingUseCase,
    required ConnectToPeerUseCase connectToPeerUseCase,
    required StopStreamingUseCase stopStreamingUseCase,
    required NetworkInfo networkInfo,
    required AdvertiseServiceUseCase advertiseUseCase,
    required EdgeNodeTelemetryService edgeTelemetryService,
  }) : _repository = repository,
       _startBroadcastingUseCase = startBroadcastingUseCase,
       _connectToPeerUseCase = connectToPeerUseCase,
       _stopStreamingUseCase = stopStreamingUseCase,
       _networkInfo = networkInfo,
       _advertiseUseCase = advertiseUseCase,
       _edgeTelemetryService = edgeTelemetryService,
       super(const StreamingInitial()) {
    on<StartBroadcastingRequested>(_onStartBroadcasting);
    on<ConnectToPeerRequested>(_onConnectToPeer);
    on<StopStreamRequested>(_onStopStream);
    on<TelemetryUpdated>(_onTelemetryUpdated);
    on<SessionStateUpdated>(_onSessionStateUpdated);

    _sessionSub = _repository.sessionStateStream.listen((session) {
      add(SessionStateUpdated(session));
    });

    _telemetrySub = _repository.telemetryStream.listen((telemetry) {
      add(TelemetryUpdated(telemetry));
    });
  }

  Future<void> _onStartBroadcasting(
    StartBroadcastingRequested event,
    Emitter<StreamingState> emit,
  ) async {
    try {
      await _repository.initialize();
      final localIp = await _networkInfo.getLocalIpAddress() ?? '127.0.0.1';

      emit(
        SignalingWaiting(
          port: event.port,
          localIp: localIp,
          localRenderer: _repository.localRenderer,
        ),
      );

      await _startBroadcastingUseCase(port: event.port);

      // Task 2.1 & 2.3: Zero-config advertising & Hardware telemetry loop
      final nodeId = localIp.replaceAll('.', '-');
      await _advertiseUseCase.execute(nodeId: nodeId, port: event.port);
      _edgeTelemetryService.start(nodeId: nodeId);
    } catch (e) {
      AppLogger.e('Failed to start broadcaster: $e');
      emit(ConnectionFailed(errorMessage: e.toString()));
    }
  }

  Future<void> _onConnectToPeer(
    ConnectToPeerRequested event,
    Emitter<StreamingState> emit,
  ) async {
    try {
      await _repository.initialize();
      emit(Connecting(signalingUrl: event.signalingUrl));

      await _connectToPeerUseCase(signalingUrl: event.signalingUrl);

      emit(
        ConnectedLive(
          isBroadcaster: false,
          peerId: event.signalingUrl,
          telemetry: StreamTelemetry.initial(),
          renderer: _repository.remoteRenderer,
        ),
      );
    } catch (e) {
      AppLogger.e('Failed to connect to peer: $e');
      emit(ConnectionFailed(errorMessage: e.toString()));
    }
  }

  Future<void> _onStopStream(
    StopStreamRequested event,
    Emitter<StreamingState> emit,
  ) async {
    try {
      await _advertiseUseCase.stop();
      _edgeTelemetryService.stop();
      await _stopStreamingUseCase();
      emit(const StreamingInitial());
    } catch (e) {
      AppLogger.e('Error stopping stream: $e');
      emit(ConnectionFailed(errorMessage: e.toString()));
    }
  }

  void _onTelemetryUpdated(
    TelemetryUpdated event,
    Emitter<StreamingState> emit,
  ) {
    if (state is ConnectedLive) {
      final current = state as ConnectedLive;
      emit(current.copyWith(telemetry: event.telemetry));
    }
  }

  void _onSessionStateUpdated(
    SessionStateUpdated event,
    Emitter<StreamingState> emit,
  ) {
    if (event.session.isActive) {
      if (state is SignalingWaiting) {
        final current = state as SignalingWaiting;
        emit(
          ConnectedLive(
            isBroadcaster: true,
            peerId: 'peer-connected',
            telemetry: StreamTelemetry.initial(),
            renderer: current.localRenderer,
          ),
        );
      }
    } else {
      if (state is ConnectedLive || state is Connecting) {
        emit(const StreamingInitial());
      }
    }
  }

  @override
  Future<void> close() async {
    await _advertiseUseCase.stop();
    _edgeTelemetryService.stop();
    await _sessionSub?.cancel();
    await _telemetrySub?.cancel();
    return super.close();
  }
}
