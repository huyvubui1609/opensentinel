import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/hud_strings.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/sentinel_theme.dart';
import '../../../streaming/presentation/bloc/streaming_bloc.dart';
import '../../../streaming/presentation/bloc/streaming_event.dart';
import '../../../streaming/presentation/bloc/streaming_state.dart';
import '../../../streaming/presentation/widgets/camera_control_toolbar.dart';
import '../../../streaming/presentation/widgets/sentinel_osd_overlay.dart';

/// Tactical HUD View for Web / Field Monitor (Task 2.5).
/// Supports zero-install browser streaming with URL parameter auto-connect (?node=192.168.1.50).
class FieldMonitorHudView extends StatefulWidget {
  const FieldMonitorHudView({super.key});

  @override
  State<FieldMonitorHudView> createState() => _FieldMonitorHudViewState();
}

class _FieldMonitorHudViewState extends State<FieldMonitorHudView> {
  late final TextEditingController _nodeController;
  late final StreamingBloc _streamingBloc;

  @override
  void initState() {
    super.initState();
    _streamingBloc = getIt<StreamingBloc>();

    String initialNode = '127.0.0.1';
    if (kIsWeb) {
      final queryParam = Uri.base.queryParameters['node'];
      if (queryParam != null && queryParam.isNotEmpty) {
        initialNode = queryParam;
      }
    }
    _nodeController = TextEditingController(text: initialNode);

    // Auto-connect if query parameter was supplied
    if (kIsWeb && Uri.base.queryParameters.containsKey('node')) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _connect();
      });
    }
  }

  @override
  void dispose() {
    _nodeController.dispose();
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

  void _connect() {
    final url = _normalizeSignalingUrl(_nodeController.text);
    _streamingBloc.add(ConnectToPeerRequested(signalingUrl: url));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StreamingBloc>.value(
      value: _streamingBloc,
      child: BlocBuilder<StreamingBloc, StreamingState>(
        builder: (context, state) {
          final isConnected = state is ConnectedLive;
          final isConnecting = state is Connecting;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header Banner
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: SentinelTheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: SentinelTheme.secondary.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.public,
                        size: 16,
                        color: SentinelTheme.secondary,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          HudStrings.fieldMonitorHeader,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            color: SentinelTheme.secondary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isConnected
                              ? SentinelTheme.primary.withValues(alpha: 0.2)
                              : SentinelTheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          isConnected ? HudStrings.statusLive : HudStrings.statusStandby,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            color: isConnected
                                ? SentinelTheme.primary
                                : SentinelTheme.textSecondary,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Controls bar
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: SentinelTheme.surface,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: SentinelTheme.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.sensors,
                        size: 16,
                        color: SentinelTheme.secondary,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'TARGET NODE:',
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
                            controller: _nodeController,
                            enabled: !isConnected && !isConnecting,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              color: SentinelTheme.textPrimary,
                              fontSize: 12,
                            ),
                            decoration: InputDecoration(
                              hintText: '192.168.1.x:8888',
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
                          label: const Text(HudStrings.btnDisconnect),
                        )
                      else
                        ElevatedButton.icon(
                          onPressed: isConnecting ? null : _connect,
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
                            isConnecting
                                ? HudStrings.btnConnecting
                                : HudStrings.btnAttachStream,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Viewport container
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
                              nodeName: 'FIELD MONITOR // ${state.peerId}',
                              telemetry: state.telemetry,
                              isLive: true,
                            ),
                            Positioned(
                              bottom: 12,
                              child: CameraControlToolbar(
                                targetNodeId: state.peerId,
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
                                  color: SentinelTheme.secondary,
                                ),
                                SizedBox(height: 12),
                                Text(
                                  'CONNECTING TO FIELD NODE STREAM...',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    color: SentinelTheme.secondary,
                                    fontSize: 11,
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
                                  Icons.sensors,
                                  size: 48,
                                  color: SentinelTheme.secondary.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'FIELD FEED RECEPTOR',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    color: SentinelTheme.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  state is ConnectionFailed
                                      ? 'ERROR: ${state.errorMessage}'
                                      : 'Specify Edge Node IP above and click Attach Stream',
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
            ),
          );
        },
      ),
    );
  }
}
