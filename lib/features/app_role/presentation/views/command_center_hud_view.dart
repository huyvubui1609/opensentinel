import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../../../../core/constants/hud_strings.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/sentinel_theme.dart';
import '../../../discovery/domain/entities/ble_device_info.dart';
import '../../../discovery/domain/entities/discovered_node.dart';
import '../../../discovery/domain/services/ble_proximity_service.dart';
import '../../../discovery/presentation/bloc/discovery_bloc.dart';
import '../../../discovery/presentation/bloc/discovery_event.dart';
import '../../../discovery/presentation/bloc/discovery_state.dart';
import '../../../local_storage/presentation/views/evidence_gallery_view.dart';
import '../../../streaming/presentation/bloc/streaming_bloc.dart';
import '../../../streaming/presentation/bloc/streaming_event.dart';
import '../../../streaming/presentation/bloc/streaming_state.dart';
import '../../../streaming/presentation/views/single_stream_view.dart';
import '../../../streaming/presentation/widgets/camera_control_toolbar.dart';
import '../../../streaming/presentation/widgets/sentinel_osd_overlay.dart';

Future<void> _connectNodeWithPairingGate(
  BuildContext context,
  DiscoveredNode node,
) async {
  final bleService = getIt<BleProximityService>();
  if (bleService.isEnforcingPhysicalPairing) {
    final isTrusted = await bleService.isNodeTrusted(node.id);
    if (!isTrusted) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '[SECURITY ENFORCEMENT] Node "${node.name}" (${node.id}) is not proximity-paired. Pair device via BLE first or disable STRICT mode.',
              style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
            ),
            backgroundColor: SentinelTheme.error,
          ),
        );
      }
      return;
    }
  }

  if (context.mounted) {
    context.read<StreamingBloc>().add(
      ConnectToPeerRequested(
        signalingUrl: 'ws://${node.host}:${node.port}/ws/signaling',
      ),
    );
  }
}

/// Tactical HUD View for Windows Desktop / Command Center (Task 2.1 & 2.4).
class CommandCenterHudView extends StatefulWidget {
  const CommandCenterHudView({super.key});

  @override
  State<CommandCenterHudView> createState() => _CommandCenterHudViewState();
}

class _CommandCenterHudViewState extends State<CommandCenterHudView> {
  bool _is1x1FocusMode = true;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<StreamingBloc>(create: (_) => getIt<StreamingBloc>()),
        BlocProvider<DiscoveryBloc>(
          create: (_) => getIt<DiscoveryBloc>()..add(const StartDiscovery()),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 950;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Primary Surveillance Area (Focus 1x1 or Matrix 2x2)
                      Expanded(flex: 3, child: _buildSurveillanceArea(context)),
                      const SizedBox(width: 16),
                      // Operations & Discovery Sidebar
                      SizedBox(
                        width: 340,
                        child: _OperationsSidebar(
                          onOpenGallery: () => _openEvidenceGallery(context),
                        ),
                      ),
                    ],
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(
                          height: 540,
                          child: _buildSurveillanceArea(context),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 440,
                          child: _OperationsSidebar(
                            onOpenGallery: () => _openEvidenceGallery(context),
                          ),
                        ),
                      ],
                    ),
                  ),
          );
        },
      ),
    );
  }

  void _openEvidenceGallery(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: SentinelTheme.surface,
        insetPadding: const EdgeInsets.all(24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: const SizedBox(
            width: 1000,
            height: 700,
            child: EvidenceGalleryView(),
          ),
        ),
      ),
    );
  }

  Widget _buildSurveillanceArea(BuildContext context) {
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
              Expanded(
                child: Text(
                  _is1x1FocusMode
                      ? HudStrings.focus1x1Title
                      : HudStrings.matrix2x2Title,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: SentinelTheme.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Evidence Gallery Modal Launcher (Task 3.3)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: SentinelTheme.surface,
                  foregroundColor: SentinelTheme.primary,
                  side: const BorderSide(color: SentinelTheme.border),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.photo_library_outlined, size: 16),
                label: const Text(
                  HudStrings.btnEvidenceGallery,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () => _openEvidenceGallery(context),
              ),
              const SizedBox(width: 8),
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
                tooltip: HudStrings.tooltip1x1,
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
                tooltip: HudStrings.tooltip2x2,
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
    return BlocBuilder<StreamingBloc, StreamingState>(
      builder: (context, streamState) {
        return BlocBuilder<DiscoveryBloc, DiscoveryState>(
          builder: (context, discState) {
            final nodes = discState.nodes;

            return GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                // Slot 1: Active primary feed if connected, or first discovered node
                _buildSlot1(context, streamState, nodes),

                // Slot 2: Second node or standby
                _buildDiscoveredOrStandbySlot(
                  context,
                  index: 1,
                  slotName: 'CHANNEL 02 // SECTOR EAST',
                  nodes: nodes,
                ),

                // Slot 3: Third node or standby
                _buildDiscoveredOrStandbySlot(
                  context,
                  index: 2,
                  slotName: 'CHANNEL 03 // PERIMETER GATE',
                  nodes: nodes,
                ),

                // Slot 4: Fourth node or standby
                _buildDiscoveredOrStandbySlot(
                  context,
                  index: 3,
                  slotName: 'CHANNEL 04 // WAREHOUSE DOCK',
                  nodes: nodes,
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildSlot1(
    BuildContext context,
    StreamingState streamState,
    List<DiscoveredNode> nodes,
  ) {
    if (streamState is ConnectedLive && streamState.renderer != null) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: SentinelTheme.primary),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Stack(
            alignment: Alignment.center,
            children: [
              RTCVideoView(
                streamState.renderer!,
                objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitContain,
              ),
              SentinelOsdOverlay(
                nodeName: 'CHANNEL 01 // ${streamState.peerId}',
                telemetry: streamState.telemetry,
                isLive: true,
              ),
              Positioned(
                bottom: 8,
                child: CameraControlToolbar(
                  targetNodeId: streamState.peerId,
                  mediaStream: streamState.renderer?.srcObject,
                  onDisconnect: () {
                    context.read<StreamingBloc>().add(
                      const StopStreamRequested(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (nodes.isNotEmpty) {
      final node = nodes.first;
      return _StandbyNodeSlot(
        name: node.name,
        host: '${node.host}:${node.port}',
        protocol: node.protocol.name.toUpperCase(),
        onConnect: () => _connectNodeWithPairingGate(context, node),
      );
    }

    return const _FeedSlot(
      name: 'CHANNEL 01 // SECTOR NORTH',
      ip: 'AWAITING NODE...',
      status: 'STANDBY',
    );
  }

  Widget _buildDiscoveredOrStandbySlot(
    BuildContext context, {
    required int index,
    required String slotName,
    required List<DiscoveredNode> nodes,
  }) {
    if (nodes.length > index) {
      final node = nodes[index];
      return _StandbyNodeSlot(
        name: node.name,
        host: '${node.host}:${node.port}',
        protocol: node.protocol.name.toUpperCase(),
        onConnect: () => _connectNodeWithPairingGate(context, node),
      );
    }

    return _FeedSlot(
      name: slotName,
      ip: 'DISCOVERY READY',
      status: 'STANDBY',
    );
  }
}

class _StandbyNodeSlot extends StatelessWidget {
  final String name;
  final String host;
  final String protocol;
  final VoidCallback onConnect;

  const _StandbyNodeSlot({
    required this.name,
    required this.host,
    required this.protocol,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: SentinelTheme.secondary.withValues(alpha: 0.6)),
      ),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.sensors,
                  size: 32,
                  color: SentinelTheme.secondary,
                ),
                const SizedBox(height: 6),
                Text(
                  name,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: SentinelTheme.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  host,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: SentinelTheme.textSecondary,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onPressed: onConnect,
                  icon: const Icon(Icons.play_arrow, size: 14),
                  label: const Text('CONNECT', style: TextStyle(fontSize: 11)),
                ),
              ],
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: SentinelTheme.surface,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                protocol,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: SentinelTheme.primary,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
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
                  color: SentinelTheme.textMuted.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 6),
                Text(
                  status,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: SentinelTheme.textMuted,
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

class _OperationsSidebar extends StatefulWidget {
  final VoidCallback onOpenGallery;

  const _OperationsSidebar({required this.onOpenGallery});

  @override
  State<_OperationsSidebar> createState() => _OperationsSidebarState();
}

class _OperationsSidebarState extends State<_OperationsSidebar> {
  int _activeTab = 0; // 0: LAN, 1: BLE
  late final BleProximityService _bleService = getIt<BleProximityService>();
  bool _isScanningBle = false;

  @override
  void initState() {
    super.initState();
    _startBleScan();
  }

  @override
  void dispose() {
    _bleService.stopProximityScan();
    super.dispose();
  }

  void _startBleScan() async {
    setState(() => _isScanningBle = true);
    await _bleService.startProximityScan();
  }

  void _stopBleScan() async {
    await _bleService.stopProximityScan();
    if (mounted) setState(() => _isScanningBle = false);
  }

  Widget _buildLanDiscoveryList() {
    return BlocBuilder<DiscoveryBloc, DiscoveryState>(
      builder: (context, state) {
        final nodes = state.nodes;
        if (nodes.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: SentinelTheme.border),
            ),
            child: const Center(
              child: Text(
                'Scanning LAN for Edge Nodes...\n(mDNS & UDP Broadcast)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: SentinelTheme.textMuted,
                  fontSize: 11,
                ),
              ),
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: SentinelTheme.border),
          ),
          child: ListView.separated(
            itemCount: nodes.length,
            separatorBuilder: (_, _) =>
                const Divider(height: 1, color: SentinelTheme.border),
            itemBuilder: (context, index) {
              final node = nodes[index];
              return ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                leading: Icon(
                  node.protocol == DiscoveryProtocol.mdns
                      ? Icons.wifi
                      : Icons.broadcast_on_personal,
                  size: 18,
                  color: SentinelTheme.primary,
                ),
                title: Text(
                  node.name,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: SentinelTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${node.host}:${node.port} [${node.protocol.name.toUpperCase()}]',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: SentinelTheme.textSecondary,
                    fontSize: 10,
                  ),
                ),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () => _connectNodeWithPairingGate(context, node),
                  child: const Text(HudStrings.btnView, style: TextStyle(fontSize: 10)),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildBleDiscoveryList() {
    return StreamBuilder<List<BleDeviceInfo>>(
      stream: _bleService.discoveredBleDevices,
      builder: (context, snapshot) {
        final devices = snapshot.data ?? [];
        if (devices.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: SentinelTheme.border),
            ),
            child: Center(
              child: Text(
                _isScanningBle
                    ? HudStrings.bleScanningPlaceholder
                    : HudStrings.bleStandbyPlaceholder,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: SentinelTheme.textMuted,
                  fontSize: 11,
                ),
              ),
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: SentinelTheme.border),
          ),
          child: ListView.separated(
            itemCount: devices.length,
            separatorBuilder: (_, _) =>
                const Divider(height: 1, color: SentinelTheme.border),
            itemBuilder: (context, index) {
              final dev = devices[index];
              final isNear = dev.isProximityEligible;
              return ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                leading: Icon(
                  Icons.bluetooth,
                  size: 18,
                  color: isNear ? SentinelTheme.primary : SentinelTheme.textMuted,
                ),
                title: Text(
                  dev.name.isNotEmpty ? dev.name : dev.id,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    color: SentinelTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  'RSSI: ${dev.rssi}dBm (~${dev.estimatedDistance.toStringAsFixed(1)}m) [${dev.proximityRange.name.toUpperCase()}]',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: isNear ? SentinelTheme.primary : SentinelTheme.textSecondary,
                    fontSize: 10,
                  ),
                ),
                trailing: isNear
                    ? ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SentinelTheme.primary,
                          foregroundColor: Colors.black,
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onPressed: () async {
                          try {
                            await _bleService.pairDevice(device: dev);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '[SECURITY] Node ${dev.id} paired and saved to trusted_nodes!',
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 11,
                                    ),
                                  ),
                                  backgroundColor: SentinelTheme.surface,
                                ),
                              );
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('BLE Pairing failed: $e'),
                                  backgroundColor: SentinelTheme.error,
                                ),
                              );
                            }
                          }
                        },
                        child: const Text(
                          HudStrings.btnPair,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: SentinelTheme.border),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          '> 2m',
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 10,
                            color: SentinelTheme.textMuted,
                          ),
                        ),
                      ),
              );
            },
          ),
        );
      },
    );
  }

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
          // Section 1: Dual Tab Switcher (LAN Nodes vs Proximity BLE)
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _activeTab = 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: _activeTab == 0
                          ? SentinelTheme.primary.withValues(alpha: 0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: _activeTab == 0
                            ? SentinelTheme.primary
                            : SentinelTheme.border,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.radar,
                          size: 14,
                          color: _activeTab == 0
                              ? SentinelTheme.primary
                              : SentinelTheme.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          HudStrings.tabLanNodes,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: _activeTab == 0
                                ? SentinelTheme.primary
                                : SentinelTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _activeTab = 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: _activeTab == 1
                          ? SentinelTheme.secondary.withValues(alpha: 0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: _activeTab == 1
                            ? SentinelTheme.secondary
                            : SentinelTheme.border,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bluetooth_searching,
                          size: 14,
                          color: _activeTab == 1
                              ? SentinelTheme.secondary
                              : SentinelTheme.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          HudStrings.tabProximityBle,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: _activeTab == 1
                                ? SentinelTheme.secondary
                                : SentinelTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Discovered Node List / BLE list
          Expanded(
            flex: 2,
            child: _activeTab == 0
                ? _buildLanDiscoveryList()
                : _buildBleDiscoveryList(),
          ),
          const SizedBox(height: 10),

          // Section 2: Tactical Logs
          const Row(
            children: [
              Icon(Icons.terminal, size: 16, color: SentinelTheme.secondary),
              SizedBox(width: 8),
              Text(
                HudStrings.tacticalLogsTitle,
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: SentinelTheme.textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Expanded(
            flex: 1,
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
                    time: 'HUD',
                    msg: 'Discovery engine active (O2 < 3s).',
                    color: SentinelTheme.primary,
                  ),
                  _LogItem(
                    time: 'HUD',
                    msg: 'RTCDataChannel "sentinel-control" ready.',
                    color: SentinelTheme.secondary,
                  ),
                  _LogItem(
                    time: 'HUD',
                    msg: 'Zero-cloud LAN pipeline operational.',
                    color: SentinelTheme.textSecondary,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Bottom Action Controls
          if (_activeTab == 0)
            ElevatedButton.icon(
              onPressed: () {
                context.read<DiscoveryBloc>().add(const StartDiscovery());
              },
              icon: const Icon(Icons.radar, size: 16),
              label: const Text(HudStrings.btnRescanLan),
            )
          else
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isScanningBle ? _stopBleScan : _startBleScan,
                    icon: Icon(
                      _isScanningBle ? Icons.stop : Icons.bluetooth_searching,
                      size: 16,
                    ),
                    label: Text(_isScanningBle ? HudStrings.btnStopBle : HudStrings.btnScanBle),
                  ),
                ),
                const SizedBox(width: 8),
                // shortcut: BLE pairing can be skipped in lab environments that rely on mDNS LAN discovery, enable strict enforcement for field deployments
                Tooltip(
                  message: HudStrings.strictTooltip,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        HudStrings.strictLabel,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 10,
                          color: SentinelTheme.textSecondary,
                        ),
                      ),
                      Switch(
                        value: _bleService.isEnforcingPhysicalPairing,
                        activeThumbColor: SentinelTheme.primary,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        onChanged: (val) {
                          setState(() => _bleService.setEnforcePhysicalPairing(val));
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: SentinelTheme.surface,
              foregroundColor: SentinelTheme.primary,
              side: const BorderSide(color: SentinelTheme.border),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            icon: const Icon(Icons.photo_library_outlined, size: 16),
            label: const Text(
              HudStrings.btnOpenGallery,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: widget.onOpenGallery,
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
