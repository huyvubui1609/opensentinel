/// Core constants for OpenSentinel.
class AppConstants {
  const AppConstants._();

  static const String appName = 'OpenSentinel';
  static const String appVersion = '1.0.0';

  // Network & Signaling defaults
  static const int defaultSignalingPort = 8888;
  static const int defaultUdpBroadcastPort = 8889;
  static const String discoveryServiceType = '_opensentinel._tcp';
  static const String defaultBroadcastAddress = '255.255.255.255';
  static const String bleServiceUuid = '6e400001-b5a3-f393-e0a9-e50e24dcca9e';
  static const String controlDataChannelLabel = 'sentinel-control';

  // Network Timeouts (Objectives O1 & O2)
  static const Duration discoveryTimeout = Duration(seconds: 3);
  static const Duration connectionTimeout = Duration(seconds: 5);
  static const Duration signalingTimeout = Duration(seconds: 10);
  static const Duration heartbeatInterval = Duration(seconds: 2);

  // Performance & OSD Targets (Objective O1: Latency < 200ms)
  static const int targetFps = 30;
  static const int maxHealthyLatencyMs = 200;
  static const int degradedLatencyMs = 500;

  // Security & Trust Boundaries
  static const int maxSignalingClients = 8; // Max concurrent LAN P2P viewers per node
  static const int maxSignalingPayloadBytes =
      65536; // 64 KB DoS protection on LAN WS

  // Accessibility & UI/UX Standards (WCAG AA)
  static const double minInteractiveTargetSize = 44.0;
}
