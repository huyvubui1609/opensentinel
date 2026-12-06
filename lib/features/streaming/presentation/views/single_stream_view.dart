import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/sentinel_theme.dart';
import '../../../local_storage/data/datasources/evidence_recording_service.dart';
import '../bloc/streaming_bloc.dart';
import '../bloc/streaming_event.dart';
import '../bloc/streaming_state.dart';
import '../widgets/camera_control_toolbar.dart';
import '../widgets/sentinel_osd_overlay.dart';

/// Single Stream Receiver & Video View for Command Center (NFR-04, Task 1.4).
class SingleStreamView extends StatefulWidget {
  const SingleStreamView({super.key});

  @override
  State<SingleStreamView> createState() => _SingleStreamViewState();
}

class _SingleStreamViewState extends State<SingleStreamView> {
  late final TextEditingController _ipController;
  late final EvidenceRecordingService _recordingService =
      getIt<EvidenceRecordingService>();
  StreamSubscription<bool>? _recordingSub;
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    // shortcut: manual IP fallback entry for dev debugging without mDNS, upgrade with historical node picker
    _ipController = TextEditingController(text: '127.0.0.1');
    _isRecording = _recordingService.isRecording;
    _recordingSub = _recordingService.isRecordingStream.listen((rec) {
      if (mounted) {
        setState(() => _isRecording = rec);
      }
    });
  }

  @override
  void dispose() {
    _recordingSub?.cancel();
    _ipController.dispose();
    super.dispose();
  }

  String _normalizeSignalingUrl(String input) {
    var raw = input.trim();
    if (raw.isEmpty) raw = '127.0.0.1';
    if (!raw.startsWith('ws://') && !raw.startsWith('wss://')) {
      raw = 'ws://$raw';
    }
    final uri = Uri.parse(raw);
    final port = uri.hasPort ? uri.port : AppConstants.defaultSignalingPort;
    final path = uri.path.isEmpty || uri.path == '/'
        ? '/ws/signaling'
        : uri.path;
    return 'ws://${uri.host}:$port$path';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StreamingBloc, StreamingState>(
      builder: (context, state) {
        final isConnected = state is ConnectedLive;
        final isConnecting = state is Connecting;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Connection Controls Bar
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: SentinelTheme.surface,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: SentinelTheme.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lan, size: 16, color: SentinelTheme.primary),
                  const SizedBox(width: 8),
                  const Text(
                    'NODE IP:',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: SentinelTheme.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 38,
                      child: TextField(
                        controller: _ipController,
                        enabled: !isConnected && !isConnecting,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          color: SentinelTheme.textPrimary,
                          fontSize: 12,
                        ),
                        decoration: InputDecoration(
                          hintText: '192.168.1.x or localhost',
                          hintStyle: const TextStyle(
                            color: SentinelTheme.textMuted,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          filled: true,
                          fillColor: Colors.black,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(4),
                            borderSide: const BorderSide(
                              color: SentinelTheme.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(4),
                            borderSide: const BorderSide(
                              color: SentinelTheme.border,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(4),
                            borderSide: const BorderSide(
                              color: SentinelTheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (isConnected)
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: SentinelTheme.error,
                      ),
                      onPressed: () {
                        context.read<StreamingBloc>().add(
                          const StopStreamRequested(),
                        );
                      },
                      icon: const Icon(Icons.stop, size: 16),
                      label: const Text('DISCONNECT'),
                    )
                  else
                    ElevatedButton.icon(
                      onPressed: isConnecting
                          ? null
                          : () {
                              final url = _normalizeSignalingUrl(
                                _ipController.text,
                              );
                              context.read<StreamingBloc>().add(
                                ConnectToPeerRequested(signalingUrl: url),
                              );
                            },
                      icon: isConnecting
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.black,
                              ),
                            )
                          : const Icon(Icons.play_arrow, size: 16),
                      label: Text(
                        isConnecting ? 'HANDSHAKING...' : 'CONNECT STREAM',
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Video Stream Viewport
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: SentinelTheme.border),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (isConnected && state.renderer != null) ...[
                        RTCVideoView(
                          state.renderer!,
                          objectFit: RTCVideoViewObjectFit
                              .RTCVideoViewObjectFitContain,
                        ),
                        SentinelOsdOverlay(
                          nodeName: 'EDGE // ${state.peerId}',
                          telemetry: state.telemetry,
                          isLive: true,
                          isRecording: _isRecording,
                        ),
                        Positioned(
                          bottom: 12,
                          child: CameraControlToolbar(
                            targetNodeId: state.peerId,
                            mediaStream: state.renderer?.srcObject,
                            onDisconnect: () {
                              context.read<StreamingBloc>().add(
                                const StopStreamRequested(),
                              );
                            },
                          ),
                        ),
                      ] else if (isConnecting) ...[
                        const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              color: SentinelTheme.primary,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'ESTABLISHING P2P WEBRTC HANDSHAKE...',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                color: SentinelTheme.primary,
                                fontSize: 11,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.videocam_outlined,
                              size: 48,
                              color: SentinelTheme.primary.withValues(
                                alpha: 0.6,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'COMMAND CENTER FEED STANDBY',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                color: SentinelTheme.textPrimary,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              state is ConnectionFailed
                                  ? 'ERROR: ${state.errorMessage}'
                                  : 'Enter Edge Node IP address above and click Connect Stream',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                color: state is ConnectionFailed
                                    ? SentinelTheme.error
                                    : SentinelTheme.textMuted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
