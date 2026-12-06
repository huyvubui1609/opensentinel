import 'package:flutter/material.dart';

import '../../../../core/theme/sentinel_theme.dart';
import '../../domain/entities/stream_telemetry.dart';

/// Tactical HUD On-Screen Display (OSD) Overlay for video streams (AGENTS.md Section 3, Task 1.5).
class SentinelOsdOverlay extends StatelessWidget {
  final String nodeName;
  final StreamTelemetry telemetry;
  final bool isLive;
  final bool isRecording;
  final VoidCallback? onToggleFullscreen;

  const SentinelOsdOverlay({
    super.key,
    required this.nodeName,
    required this.telemetry,
    this.isLive = true,
    this.isRecording = false,
    this.onToggleFullscreen,
  });

  @override
  Widget build(BuildContext context) {
    final fpsColor = SentinelTheme.getFpsColor(telemetry.fps);
    final latencyColor = SentinelTheme.getLatencyColor(telemetry.rttMs);
    final lossColor = _getLossColor(telemetry.packetLossPercent);

    return Positioned.fill(
      child: IgnorePointer(
        ignoring: false,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Top Bar: Node info & Live indicator
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: SentinelTheme.surface.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: SentinelTheme.border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: isLive
                                ? SentinelTheme.primary
                                : SentinelTheme.error,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          nodeName,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            color: SentinelTheme.textPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: SentinelTheme.surface.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: isRecording ? SentinelTheme.error : SentinelTheme.border,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isRecording) ...[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: SentinelTheme.error,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'REC',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              color: SentinelTheme.error,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          isLive ? (isRecording ? '[STREAM]' : 'REC [LIVE]') : 'OFFLINE',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            color: isLive
                                ? SentinelTheme.primary
                                : SentinelTheme.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Bottom Bar: Telemetry Stats HUD
              Row(
                children: [
                  _OsdMetricChip(
                    label: 'FPS',
                    value: telemetry.fps.toStringAsFixed(0),
                    valueColor: fpsColor,
                  ),
                  const SizedBox(width: 8),
                  _OsdMetricChip(
                    label: 'RTT',
                    value: '${telemetry.rttMs} ms',
                    valueColor: latencyColor,
                  ),
                  const SizedBox(width: 8),
                  _OsdMetricChip(
                    label: 'BITRATE',
                    value: '${telemetry.bitrateKbps} kbps',
                    valueColor: SentinelTheme.textPrimary,
                  ),
                  const SizedBox(width: 8),
                  _OsdMetricChip(
                    label: 'LOSS',
                    value: '${telemetry.packetLossPercent.toStringAsFixed(1)}%',
                    valueColor: lossColor,
                  ),
                  const Spacer(),
                  if (onToggleFullscreen != null)
                    IconButton(
                      icon: const Icon(
                        Icons.fullscreen,
                        color: SentinelTheme.textSecondary,
                        size: 20,
                      ),
                      onPressed: onToggleFullscreen,
                      tooltip: 'Toggle Fullscreen',
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Color _getLossColor(double loss) {
    if (loss < 2.0) return SentinelTheme.primary;
    if (loss < 5.0) return SentinelTheme.warning;
    return SentinelTheme.error;
  }
}

class _OsdMetricChip extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _OsdMetricChip({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: SentinelTheme.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: SentinelTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(
              fontFamily: 'monospace',
              color: SentinelTheme.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'monospace',
              color: valueColor,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
