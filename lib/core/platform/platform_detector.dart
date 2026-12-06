import 'dart:io' as io;
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Supported operational roles in OpenSentinel.
enum PlatformRole {
  /// Edge Node (Android / IoT): Captures video, collects telemetry, streams to network.
  edgeNode,

  /// Command Center (Windows / Desktop): Oversees all nodes, renders multi-camera HUD, issues commands.
  commandCenter,

  /// Field Monitor (Web / Observer): Lightweight observer viewing video feeds and active alert telemetry.
  fieldMonitor,
}

/// Alias matching AGENTS.md naming convention.
typedef AppRole = PlatformRole;

extension PlatformRoleExtension on PlatformRole {
  String get displayName {
    switch (this) {
      case PlatformRole.edgeNode:
        return 'Edge Node';
      case PlatformRole.commandCenter:
        return 'Command Center';
      case PlatformRole.fieldMonitor:
        return 'Field Monitor';
    }
  }

  String get description {
    switch (this) {
      case PlatformRole.edgeNode:
        return 'Sensor & Video Streaming Edge Node';
      case PlatformRole.commandCenter:
        return 'Central Tactical Operations & Monitoring';
      case PlatformRole.fieldMonitor:
        return 'Web-based Field Observation & Telemetry';
    }
  }
}

abstract class PlatformDetector {
  bool get isWeb;
  bool get isAndroid;
  bool get isWindows;
  bool get isIos;
  bool get isMacOs;
  bool get isLinux;
  PlatformRole get defaultRole;
  String get platformName;
}

@LazySingleton(as: PlatformDetector)
class PlatformDetectorImpl implements PlatformDetector {
  const PlatformDetectorImpl();

  @override
  bool get isWeb => kIsWeb;

  @override
  bool get isAndroid => !kIsWeb && io.Platform.isAndroid;

  @override
  bool get isWindows => !kIsWeb && io.Platform.isWindows;

  @override
  bool get isIos => !kIsWeb && io.Platform.isIOS;

  @override
  bool get isMacOs => !kIsWeb && io.Platform.isMacOS;

  @override
  bool get isLinux => !kIsWeb && io.Platform.isLinux;

  @override
  PlatformRole get defaultRole {
    if (isWeb) return PlatformRole.fieldMonitor;
    if (isAndroid) return PlatformRole.edgeNode;
    if (isWindows) return PlatformRole.commandCenter;
    return PlatformRole.commandCenter;
  }

  @override
  String get platformName {
    if (isWeb) return 'Web Browser';
    if (isAndroid) return 'Android';
    if (isWindows) return 'Windows Desktop';
    if (isIos) return 'iOS';
    if (isMacOs) return 'macOS';
    if (isLinux) return 'Linux';
    return 'Unknown Platform';
  }
}
