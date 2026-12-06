/// Centralized Tactical Mission Control HUD Strings & Labels.
/// Follows Late 2025 - 2026 Flutter best practices for maintainability and localization readiness.
abstract final class HudStrings {
  // Command Center HUD Titles & Mode Switcher
  static const String focus1x1Title = 'TACTICAL FOCUS // P2P LIVE STREAM (1x1)';
  static const String matrix2x2Title = 'TACTICAL MATRIX // 4 CHANNELS (2x2)';
  static const String btnEvidenceGallery = 'EVIDENCE GALLERY';
  static const String tooltip1x1 = '1x1 Direct Focus View';
  static const String tooltip2x2 = '2x2 Matrix Grid View';

  // Tabs & Navigation
  static const String tabLanNodes = 'LAN NODES';
  static const String tabProximityBle = 'PROXIMITY BLE';
  static const String tacticalLogsTitle = 'TACTICAL LOGS';

  // Common Action Buttons
  static const String btnDisconnect = 'DISCONNECT';
  static const String btnConnectStream = 'CONNECT STREAM';
  static const String btnConnecting = 'HANDSHAKING...';
  static const String btnAttachStream = 'ATTACH STREAM';
  static const String btnRescanLan = 'RE-SCAN LAN NODES';
  static const String btnScanBle = 'SCAN BLE';
  static const String btnStopBle = 'STOP BLE';
  static const String btnOpenGallery = 'OPEN EVIDENCE GALLERY';
  static const String btnView = 'VIEW';
  static const String btnPair = 'PAIR (<2m)';

  // Input Labels & Placeholders
  static const String nodeIpLabel = 'NODE IP:';
  static const String nodeIpHint = '192.168.1.x or localhost';
  static const String signalingUrlLabel = 'SIGNALING URL:';
  static const String signalingUrlHint =
      'ws://192.168.1.x:8888/ws/signaling or 192.168.1.x';

  // Status Labels
  static const String statusLive = 'P2P LIVE';
  static const String statusStandby = 'STANDBY';
  static const String statusOffline = 'OFFLINE';
  static const String statusBroadcasting = 'SERVER RUNNING // WAITING FOR PEER';
  static const String statusStreamingLive =
      'P2P PEER CONNECTED // STREAMING LIVE';
  static const String statusReadyBroadcast = 'STANDBY // READY TO BROADCAST';

  // Handshake & Standby Messages
  static const String handshakeProgress =
      'ESTABLISHING P2P WEBRTC HANDSHAKE...';
  static const String standbyTitle = 'COMMAND CENTER FEED STANDBY';
  static const String standbySubtitle =
      'Enter Edge Node IP address above and click Connect Stream';
  static const String fieldMonitorHeader =
      'WEB FIELD MONITOR // REMOTE OBSERVATION CONSOLE';
  static const String fieldStandbyTitle = 'REMOTE FIELD MONITOR STANDBY';
  static const String fieldStandbySubtitle =
      'Enter Edge Node WebSocket signaling URL above to observe stream';

  // Discovery Placeholders
  static const String lanScanningPlaceholder =
      'Scanning LAN for Edge Nodes...\n(mDNS & UDP Broadcast)';
  static const String bleScanningPlaceholder =
      'Scanning for Proximity BLE Beacons...\nUUID: 0000FEA0-...\n(Bring device < 2m / >= -65dBm)';
  static const String bleStandbyPlaceholder =
      'BLE Scanner Standby\nClick SCAN BLE to search';

  // Security & Enforcement
  static const String strictLabel = 'STRICT';
  static const String strictTooltip =
      'Strict Proximity Policy: reject unauthenticated nodes';
  static const String blockedNotPaired =
      '[SECURITY ENFORCEMENT] Node is not proximity-paired. Pair device via BLE first or disable STRICT mode.';
}
