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
import '../../../streaming/presentation/widgets/sentinel_osd_overlay.dart';

/// Tactical HUD View for Android / Edge Nodes (NFR-04, NFR-07, Task 1.1 & Task 1.2).
class EdgeNodeHudView extends StatelessWidget {
  const EdgeNodeHudView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StreamingBloc>(
      create: (_) => getIt<StreamingBloc>(),
      child: const _EdgeNodeHudBody(),
    );
  }
}

class _EdgeNodeHudBody extends StatefulWidget {
  const _EdgeNodeHudBody();

  @override
  State<_EdgeNodeHudBody> createState() => _EdgeNodeHudBodyState();
}

class _EdgeNodeHudBodyState extends State<_EdgeNodeHudBody> {
  bool _isStealthMode = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StreamingBloc, StreamingState>(
      builder: (context, state) {
        final isBroadcasting = state is SignalingWaiting ||
            (state is ConnectedLive && state.isBroadcaster);

        final (statusText, ipText, statusColor) = switch (state) {
          SignalingWaiting(:final localIp, :final port) => (
            HudStrings.statusBroadcasting,
            '$localIp:$port',
            SentinelTheme.primary,
          ),
          ConnectedLive() => (
            HudStrings.statusStreamingLive,
            'PORT :${AppConstants.defaultSignalingPort}',
            SentinelTheme.primary,
          ),
          ConnectionFailed(:final errorMessage) => (
            'ERROR: $errorMessage',
            HudStrings.statusOffline,
            SentinelTheme.error,
          ),
          StreamingInitial() || Connecting() => (
            HudStrings.statusReadyBroadcast,
            'PORT :${AppConstants.defaultSignalingPort}',
            SentinelTheme.warning,
          ),
        };

        final RTCVideoRenderer? activeRenderer = switch (state) {
          SignalingWaiting(:final localRenderer) => localRenderer,
          ConnectedLive(:final isBroadcaster, :final renderer)
              when isBroadcaster =>
            renderer,
          _ => null,
        };

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Status Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: SentinelTheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        statusText,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      ipText,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        color: SentinelTheme.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Action Toolbar
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isBroadcasting
                            ? SentinelTheme.error
                            : SentinelTheme.primary,
                      ),
                      onPressed: () {
                        if (isBroadcasting) {
                          if (_isStealthMode) {
                            setState(() => _isStealthMode = false);
                          }
                          context.read<StreamingBloc>().add(
                            const StopStreamRequested(),
                          );
                        } else {
                          context.read<StreamingBloc>().add(
                            const StartBroadcastingRequested(),
                          );
                        }
                      },
                      icon: Icon(
                        isBroadcasting ? Icons.stop : Icons.sensors,
                        size: 16,
                      ),
                      label: Text(
                        isBroadcasting
                            ? 'STOP BROADCASTING'
                            : 'START EMBEDDED BROADCASTER',
                      ),
                    ),
                  ),
                  if (isBroadcasting) ...[
                    const SizedBox(width: 8),
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: _isStealthMode
                            ? SentinelTheme.primary
                            : SentinelTheme.surface,
                      ),
                      tooltip: _isStealthMode
                          ? 'Exit Stealth Mode'
                          : 'Enter Stealth Mode (AMOLED Black Screen)',
                      onPressed: () {
                        setState(() {
                          _isStealthMode = !_isStealthMode;
                        });
                      },
                      icon: Icon(
                        _isStealthMode
                            ? Icons.visibility_off
                            : Icons.nightlight_round,
                        color: _isStealthMode
                            ? Colors.black
                            : SentinelTheme.textSecondary,
                        size: 18,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),

              // Viewfinder / Stream Display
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
                        if (isBroadcasting && activeRenderer != null && !_isStealthMode) ...[
                          RTCVideoView(
                            activeRenderer,
                            mirror: false,
                            objectFit: RTCVideoViewObjectFit
                                .RTCVideoViewObjectFitContain,
                          ),
                          if (state is ConnectedLive)
                            SentinelOsdOverlay(
                              nodeName: 'EDGE // LOCAL CAMERA',
                              telemetry: state.telemetry,
                              isLive: true,
                            )
                          else
                            Positioned(
                              top: 12,
                              left: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: SentinelTheme.surface.withValues(
                                    alpha: 0.85,
                                  ),
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: SentinelTheme.border,
                                  ),
                                ),
                                child: const Text(
                                  'AWAITING PEER OFFER...',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    color: SentinelTheme.warning,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ] else ...[
                          CustomPaint(
                            size: Size.infinite,
                            painter: _TacticalCrosshairPainter(),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.videocam_outlined,
                                size: 48,
                                color: SentinelTheme.primary.withValues(
                                  alpha: 0.8,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'CAMERA FEED STANDBY',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  color: SentinelTheme.textPrimary,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Click "Start Embedded Broadcaster" above to begin LAN stream',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  color: SentinelTheme.textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (_isStealthMode)
                          Positioned.fill(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onDoubleTap: () {
                                setState(() {
                                  _isStealthMode = false;
                                });
                              },
                              child: Container(
                                color: Colors.black,
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.shield_outlined,
                                      color: Colors.white.withAlpha(20),
                                      size: 48,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'STEALTH MODE ACTIVE // AMOLED 0-NIT',
                                      style: TextStyle(
                                        fontFamily: 'monospace',
                                        color: Colors.white.withAlpha(40),
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Double-tap anywhere to exit stealth preview',
                                      style: TextStyle(
                                        fontFamily: 'monospace',
                                        color: Colors.white.withAlpha(25),
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Telemetry status strip
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      label: 'BATTERY',
                      value: '100% (AC)',
                      icon: Icons.battery_charging_full,
                      accentColor: SentinelTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      label: 'THERMAL',
                      value: 'NORMAL 34°C',
                      icon: Icons.thermostat_outlined,
                      accentColor: SentinelTheme.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      label: 'NETWORK',
                      value: 'WIFI LAN',
                      icon: Icons.wifi,
                      accentColor: SentinelTheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SentinelTheme.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: SentinelTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: accentColor),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: SentinelTheme.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'monospace',
              color: accentColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _TacticalCrosshairPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = SentinelTheme.border.withValues(alpha: 0.5)
      ..strokeWidth = 1.0;

    final cx = size.width / 2;
    final cy = size.height / 2;

    // Center crosshair lines
    canvas.drawLine(Offset(cx - 20, cy), Offset(cx - 5, cy), paint);
    canvas.drawLine(Offset(cx + 5, cy), Offset(cx + 20, cy), paint);
    canvas.drawLine(Offset(cx, cy - 20), Offset(cx, cy - 5), paint);
    canvas.drawLine(Offset(cx, cy + 5), Offset(cx, cy + 20), paint);

    // Corner brackets
    const bracketSize = 16.0;
    // Top-left
    canvas.drawLine(
      const Offset(24, 24),
      const Offset(24 + bracketSize, 24),
      paint,
    );
    canvas.drawLine(
      const Offset(24, 24),
      const Offset(24, 24 + bracketSize),
      paint,
    );
    // Top-right
    canvas.drawLine(
      Offset(size.width - 24, 24),
      Offset(size.width - 24 - bracketSize, 24),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - 24, 24),
      Offset(size.width - 24, 24 + bracketSize),
      paint,
    );
    // Bottom-left
    canvas.drawLine(
      Offset(24, size.height - 24),
      Offset(24 + bracketSize, size.height - 24),
      paint,
    );
    canvas.drawLine(
      Offset(24, size.height - 24),
      Offset(24, size.height - 24 - bracketSize),
      paint,
    );
    // Bottom-right
    canvas.drawLine(
      Offset(size.width - 24, size.height - 24),
      Offset(size.width - 24 - bracketSize, size.height - 24),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - 24, size.height - 24),
      Offset(size.width - 24, size.height - 24 - bracketSize),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
