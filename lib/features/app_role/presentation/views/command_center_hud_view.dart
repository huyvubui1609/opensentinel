import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/sentinel_theme.dart';
import '../../../streaming/presentation/bloc/streaming_bloc.dart';
import '../../../streaming/presentation/views/single_stream_view.dart';

/// Tactical HUD View for Windows Desktop / Command Center.
class CommandCenterHudView extends StatefulWidget {
  const CommandCenterHudView({super.key});

  @override
  State<CommandCenterHudView> createState() => _CommandCenterHudViewState();
}

class _CommandCenterHudViewState extends State<CommandCenterHudView> {
  bool _is1x1FocusMode = true;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StreamingBloc>(
      create: (_) => getIt<StreamingBloc>(),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 900;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Primary Surveillance Area (Focus 1x1 or Matrix 2x2)
                      Expanded(flex: 3, child: _buildSurveillanceArea()),
                      const SizedBox(width: 16),
                      // Operations & Telemetry Sidebar
                      const SizedBox(width: 320, child: _OperationsSidebar()),
                    ],
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(height: 520, child: _buildSurveillanceArea()),
                        const SizedBox(height: 16),
                        const SizedBox(
                          height: 380,
                          child: _OperationsSidebar(),
                        ),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildSurveillanceArea() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Mode Selector & Status Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: SentinelTheme.surface,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: SentinelTheme.border),
          ),
          child: Row(
            children: [
              Icon(
                _is1x1FocusMode ? Icons.crop_square : Icons.grid_view,
                size: 16,
                color: SentinelTheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                _is1x1FocusMode
                    ? 'TACTICAL FOCUS // P2P LIVE STREAM (1x1)'
                    : 'TACTICAL MATRIX // 4 CAMERAS MONITORED (2x2)',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: SentinelTheme.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              // View switcher toggle buttons
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.crop_square,
                  size: 18,
                  color: _is1x1FocusMode
                      ? SentinelTheme.primary
                      : SentinelTheme.textMuted,
                ),
                tooltip: '1x1 Direct Focus View',
                onPressed: () {
                  setState(() => _is1x1FocusMode = true);
                },
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.grid_view,
                  size: 18,
                  color: !_is1x1FocusMode
                      ? SentinelTheme.primary
                      : SentinelTheme.textMuted,
                ),
                tooltip: '2x2 Matrix Grid View',
                onPressed: () {
                  setState(() => _is1x1FocusMode = false);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Main Display Area
        Expanded(
          child: _is1x1FocusMode
              ? const SingleStreamView()
              : const _SurveillanceGrid(),
        ),
      ],
    );
  }
}

class _SurveillanceGrid extends StatelessWidget {
  const _SurveillanceGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      physics: const NeverScrollableScrollPhysics(),
      children: const [
        _FeedSlot(
          name: 'NODE-01 // SECTOR NORTH',
          ip: '192.168.1.101',
          status: 'STANDBY',
        ),
        _FeedSlot(
          name: 'NODE-02 // PERIMETER GATE',
          ip: '192.168.1.102',
          status: 'OFFLINE',
        ),
        _FeedSlot(
          name: 'NODE-03 // MAIN ENTRY',
          ip: '192.168.1.103',
          status: 'STANDBY',
        ),
        _FeedSlot(
          name: 'NODE-04 // WAREHOUSE DOCK',
          ip: '192.168.1.104',
          status: 'OFFLINE',
        ),
      ],
    );
  }
}

class _FeedSlot extends StatelessWidget {
  final String name;
  final String ip;
  final String status;

  const _FeedSlot({required this.name, required this.ip, required this.status});

  @override
  Widget build(BuildContext context) {
    final isOnline = status == 'STANDBY';
    final accentColor = isOnline
        ? SentinelTheme.primary
        : SentinelTheme.textMuted;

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
                  _LogItem(
                    time: '12:00:01',
                    msg: 'Command Center booted.',
                    color: SentinelTheme.primary,
                  ),
                  _LogItem(
                    time: '12:00:02',
                    msg: 'WebRTC P2P engine initialized.',
                    color: SentinelTheme.secondary,
                  ),
                  _LogItem(
                    time: '12:00:05',
                    msg: 'Ready for LAN signaling handshake.',
                    color: SentinelTheme.textSecondary,
                  ),
                  _LogItem(
                    time: '12:00:08',
                    msg: 'Zero active intrusions reported.',
                    color: SentinelTheme.primary,
                  ),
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
        style: TextStyle(fontFamily: 'monospace', fontSize: 10, color: color),
      ),
    );
  }
}
