import 'package:flutter/material.dart';
import '../../../../core/theme/sentinel_theme.dart';

/// Tactical HUD View for Windows Desktop / Command Center.
class CommandCenterHudView extends StatelessWidget {
  const CommandCenterHudView({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 900;

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: isWide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Surveillance Grid (Primary Area)
                    const Expanded(
                      flex: 3,
                      child: _SurveillanceGrid(),
                    ),
                    const SizedBox(width: 16),
                    // Operations & Telemetry Sidebar
                    const SizedBox(
                      width: 320,
                      child: _OperationsSidebar(),
                    ),
                  ],
                )
              : const SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: 480, child: _SurveillanceGrid()),
                      SizedBox(height: 16),
                      SizedBox(height: 380, child: _OperationsSidebar()),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _SurveillanceGrid extends StatelessWidget {
  const _SurveillanceGrid();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Grid Controls Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: SentinelTheme.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: SentinelTheme.border),
          ),
          child: const Row(
            children: [
              Icon(Icons.grid_view, size: 16, color: SentinelTheme.primary),
              SizedBox(width: 8),
              Text(
                'TACTICAL MATRIX // 4 CAMERAS MONITORED',
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: SentinelTheme.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Spacer(),
              Text(
                'STATUS: ARMED',
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: SentinelTheme.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2x2 Grid of Feeds
        Expanded(
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            physics: const NeverScrollableScrollPhysics(),
            children: const [
              _FeedSlot(name: 'NODE-01 // SECTOR NORTH', ip: '192.168.1.101', status: 'STANDBY'),
              _FeedSlot(name: 'NODE-02 // PERIMETER GATE', ip: '192.168.1.102', status: 'OFFLINE'),
              _FeedSlot(name: 'NODE-03 // MAIN ENTRY', ip: '192.168.1.103', status: 'STANDBY'),
              _FeedSlot(name: 'NODE-04 // WAREHOUSE DOCK', ip: '192.168.1.104', status: 'OFFLINE'),
            ],
          ),
        ),
      ],
    );
  }
}

class _FeedSlot extends StatelessWidget {
  final String name;
  final String ip;
  final String status;

  const _FeedSlot({
    required this.name,
    required this.ip,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isOnline = status == 'STANDBY';
    final accentColor = isOnline ? SentinelTheme.primary : SentinelTheme.textMuted;

    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: SentinelTheme.border),
      ),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.videocam_outlined,
                  size: 32,
                  color: accentColor.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 6),
                Text(
                  status,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: accentColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          // Top bar overlay
          Positioned(
            top: 8,
            left: 8,
            right: 8,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: SentinelTheme.textPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  ip,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: SentinelTheme.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OperationsSidebar extends StatelessWidget {
  const _OperationsSidebar();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SentinelTheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: SentinelTheme.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.terminal, size: 16, color: SentinelTheme.primary),
              SizedBox(width: 8),
              Text(
                'TACTICAL LOGS',
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: SentinelTheme.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: SentinelTheme.border),
              ),
              child: ListView(
                children: const [
                  _LogItem(time: '12:00:01', msg: 'Command Center booted.', color: SentinelTheme.primary),
                  _LogItem(time: '12:00:02', msg: 'Signaling listener bound :8888', color: SentinelTheme.secondary),
                  _LogItem(time: '12:00:05', msg: 'Local subnet scan initiated.', color: SentinelTheme.textSecondary),
                  _LogItem(time: '12:00:08', msg: 'Zero active intrusions reported.', color: SentinelTheme.primary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.radar, size: 16),
            label: const Text('DISCOVER NODES (mDNS)'),
          ),
        ],
      ),
    );
  }
}

class _LogItem extends StatelessWidget {
  final String time;
  final String msg;
  final Color color;

  const _LogItem({required this.time, required this.msg, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Text(
        '[$time] $msg',
        style: TextStyle(
          fontFamily: 'monospace',
          fontSize: 10,
          color: color,
        ),
      ),
    );
  }
}
