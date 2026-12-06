import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/stream_session.dart';
import '../../domain/entities/stream_telemetry.dart';

/// Dart 3 Sealed Class hierarchy for StreamingEvent.
sealed class StreamingEvent {
  const StreamingEvent();
}

final class StartBroadcastingRequested extends StreamingEvent {
  final int port;

  const StartBroadcastingRequested({
    this.port = AppConstants.defaultSignalingPort,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StartBroadcastingRequested &&
          runtimeType == other.runtimeType &&
          port == other.port;

  @override
  int get hashCode => port.hashCode;

  @override
  String toString() => 'StartBroadcastingRequested(port: $port)';
}

final class ConnectToPeerRequested extends StreamingEvent {
  final String signalingUrl;

  const ConnectToPeerRequested({required this.signalingUrl});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectToPeerRequested &&
          runtimeType == other.runtimeType &&
          signalingUrl == other.signalingUrl;

  @override
  int get hashCode => signalingUrl.hashCode;

  @override
  String toString() => 'ConnectToPeerRequested(signalingUrl: $signalingUrl)';
}

final class StopStreamRequested extends StreamingEvent {
  const StopStreamRequested();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is StopStreamRequested;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'StopStreamRequested()';
}

final class TelemetryUpdated extends StreamingEvent {
  final StreamTelemetry telemetry;

  const TelemetryUpdated(this.telemetry);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TelemetryUpdated &&
          runtimeType == other.runtimeType &&
          telemetry == other.telemetry;

  @override
  int get hashCode => telemetry.hashCode;

  @override
  String toString() => 'TelemetryUpdated($telemetry)';
}

final class SessionStateUpdated extends StreamingEvent {
  final StreamSession session;

  const SessionStateUpdated(this.session);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionStateUpdated &&
          runtimeType == other.runtimeType &&
          session == other.session;

  @override
  int get hashCode => session.hashCode;

  @override
  String toString() => 'SessionStateUpdated($session)';
}
