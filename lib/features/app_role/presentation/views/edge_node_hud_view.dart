import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/sentinel_theme.dart';

/// Tactical HUD View for Android / Edge Nodes.
class EdgeNodeHudView extends StatelessWidget {
  const EdgeNodeHudView({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Status Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: SentinelTheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: SentinelTheme.primaryDim),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: SentinelTheme.primary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'NODE READY // LOCAL BROADCASTER',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: SentinelTheme.primary,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                Text(
                  'PORT :${AppConstants.defaultSignalingPort}',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: SentinelTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Viewfinder / Stream Placeholder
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
                  // Tactical crosshair overlay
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
                        color: SentinelTheme.primary.withValues(alpha: 0.8),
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
                        'Awaiting WebRTC Peer Offer...',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          color: SentinelTheme.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  // HUD corner tags
                  const Positioned(
                    top: 12,
                    left: 12,
                    child: Text(
                      'REC [IDLE]  FPS: 30',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        color: SentinelTheme.warning,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Positioned(
                    bottom: 12,
                    left: 12,
                    child: Text(
                      'RES: 1080p | CODEC: H.264',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        color: SentinelTheme.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  const Positioned(
                    bottom: 12,
                    right: 12,
                    child: Text(
                      'PWR: WAKELOCK ON',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        color: SentinelTheme.primary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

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
                  value: 'WIFI 5GHz',
                  icon: Icons.wifi,
                  accentColor: SentinelTheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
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
    canvas.drawLine(const Offset(24, 24), const Offset(24 + bracketSize, 24), paint);
    canvas.drawLine(const Offset(24, 24), const Offset(24, 24 + bracketSize), paint);
    // Top-right
    canvas.drawLine(Offset(size.width - 24, 24), Offset(size.width - 24 - bracketSize, 24), paint);
    canvas.drawLine(Offset(size.width - 24, 24), Offset(size.width - 24, 24 + bracketSize), paint);
    // Bottom-left
    canvas.drawLine(Offset(24, size.height - 24), Offset(24 + bracketSize, size.height - 24), paint);
    canvas.drawLine(Offset(24, size.height - 24), Offset(24, size.height - 24 - bracketSize), paint);
    // Bottom-right
    canvas.drawLine(Offset(size.width - 24, size.height - 24), Offset(size.width - 24 - bracketSize, size.height - 24), paint);
    canvas.drawLine(Offset(size.width - 24, size.height - 24), Offset(size.width - 24, size.height - 24 - bracketSize), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
