import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../../domain/entities/stream_telemetry.dart';

/// Dart 3 Sealed Class hierarchy for StreamingState.
/// Enables compiler exhaustiveness checking across all pattern-matching switches.
sealed class StreamingState {
  const StreamingState();
}

final class StreamingInitial extends StreamingState {
  const StreamingInitial();

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is StreamingInitial;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'StreamingInitial()';
}

final class SignalingWaiting extends StreamingState {
  final int port;
  final String localIp;
  final RTCVideoRenderer? localRenderer;

  const SignalingWaiting({
    required this.port,
    required this.localIp,
    this.localRenderer,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SignalingWaiting &&
          runtimeType == other.runtimeType &&
          port == other.port &&
          localIp == other.localIp &&
          localRenderer == other.localRenderer;

  @override
  int get hashCode => Object.hash(port, localIp, localRenderer);

  @override
  String toString() =>
      'SignalingWaiting(port: $port, localIp: $localIp, localRenderer: $localRenderer)';
}

final class Connecting extends StreamingState {
  final String signalingUrl;

  const Connecting({required this.signalingUrl});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Connecting &&
          runtimeType == other.runtimeType &&
          signalingUrl == other.signalingUrl;

  @override
  int get hashCode => signalingUrl.hashCode;

  @override
  String toString() => 'Connecting(signalingUrl: $signalingUrl)';
}

final class ConnectedLive extends StreamingState {
  final bool isBroadcaster;
  final String peerId;
  final StreamTelemetry telemetry;
  final RTCVideoRenderer? renderer;

  const ConnectedLive({
    required this.isBroadcaster,
    required this.peerId,
    required this.telemetry,
    this.renderer,
  });

  ConnectedLive copyWith({
    bool? isBroadcaster,
    String? peerId,
    StreamTelemetry? telemetry,
    RTCVideoRenderer? renderer,
  }) {
    return ConnectedLive(
      isBroadcaster: isBroadcaster ?? this.isBroadcaster,
      peerId: peerId ?? this.peerId,
      telemetry: telemetry ?? this.telemetry,
      renderer: renderer ?? this.renderer,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectedLive &&
          runtimeType == other.runtimeType &&
          isBroadcaster == other.isBroadcaster &&
          peerId == other.peerId &&
          telemetry == other.telemetry &&
          renderer == other.renderer;

  @override
  int get hashCode => Object.hash(isBroadcaster, peerId, telemetry, renderer);

  @override
  String toString() =>
      'ConnectedLive(isBroadcaster: $isBroadcaster, peerId: $peerId, telemetry: $telemetry)';
}

final class ConnectionFailed extends StreamingState {
  final String errorMessage;

  const ConnectionFailed({required this.errorMessage});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ConnectionFailed &&
          runtimeType == other.runtimeType &&
          errorMessage == other.errorMessage;

  @override
  int get hashCode => errorMessage.hashCode;

  @override
  String toString() => 'ConnectionFailed(errorMessage: $errorMessage)';
}
