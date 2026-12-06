import 'package:flutter/material.dart';
import '../../../../core/theme/sentinel_theme.dart';

/// Tactical HUD View for Web / Field Monitor.
class FieldMonitorHudView extends StatelessWidget {
  const FieldMonitorHudView({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Stream selector / URL banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                    'WEB FIELD MONITOR // REMOTE OBSERVATION CONSOLE',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: SentinelTheme.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: SentinelTheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'P2P WEBRTC: READY',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: SentinelTheme.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Central live viewer container
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: SentinelTheme.border),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.sensors,
                        size: 48,
                        color: SentinelTheme.secondary.withValues(alpha: 0.6),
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
                      const Text(
                        'Select an active Edge Node to observe stream',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          color: SentinelTheme.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  // Stream metrics header
                  const Positioned(
                    top: 12,
                    right: 12,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _StatChip(label: 'LATENCY', value: '< 120ms'),
                        SizedBox(width: 8),
                        _StatChip(label: 'PACKET LOSS', value: '0.0%'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Controls & node picker
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.sync, size: 16),
                  label: const Text('REFRESH ACTIVE CHANNELS'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.play_arrow, size: 16),
                  label: const Text('ATTACH STREAM'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: SentinelTheme.border),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          fontFamily: 'monospace',
          color: SentinelTheme.textSecondary,
          fontSize: 10,
        ),
      ),
    );
  }
}
