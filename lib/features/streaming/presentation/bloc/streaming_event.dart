import 'package:equatable/equatable.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/stream_session.dart';
import '../../domain/entities/stream_telemetry.dart';

abstract class StreamingEvent extends Equatable {
  const StreamingEvent();

  @override
  List<Object?> get props => [];
}

class StartBroadcastingRequested extends StreamingEvent {
  final int port;

  const StartBroadcastingRequested({
    this.port = AppConstants.defaultSignalingPort,
  });

  @override
  List<Object?> get props => [port];
}

class ConnectToPeerRequested extends StreamingEvent {
  final String signalingUrl;

  const ConnectToPeerRequested({required this.signalingUrl});

  @override
  List<Object?> get props => [signalingUrl];
}

class StopStreamRequested extends StreamingEvent {
  const StopStreamRequested();
}

class TelemetryUpdated extends StreamingEvent {
  final StreamTelemetry telemetry;

  const TelemetryUpdated(this.telemetry);

  @override
  List<Object?> get props => [telemetry];
}

class SessionStateUpdated extends StreamingEvent {
  final StreamSession session;

  const SessionStateUpdated(this.session);

  @override
  List<Object?> get props => [session];
}
