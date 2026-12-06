import 'package:equatable/equatable.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import '../../domain/entities/stream_telemetry.dart';

abstract class StreamingState extends Equatable {
  const StreamingState();

  @override
  List<Object?> get props => [];
}

class StreamingInitial extends StreamingState {
  const StreamingInitial();
}

class SignalingWaiting extends StreamingState {
  final int port;
  final String localIp;
  final RTCVideoRenderer? localRenderer;

  const SignalingWaiting({
    required this.port,
    required this.localIp,
    this.localRenderer,
  });

  @override
  List<Object?> get props => [port, localIp, localRenderer];
}

class Connecting extends StreamingState {
  final String signalingUrl;

  const Connecting({required this.signalingUrl});

  @override
  List<Object?> get props => [signalingUrl];
}

class ConnectedLive extends StreamingState {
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
  List<Object?> get props => [isBroadcaster, peerId, telemetry, renderer];
}

class ConnectionFailed extends StreamingState {
  final String errorMessage;

  const ConnectionFailed({required this.errorMessage});

  @override
  List<Object?> get props => [errorMessage];
}
