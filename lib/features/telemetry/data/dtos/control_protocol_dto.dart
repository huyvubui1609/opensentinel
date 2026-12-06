import 'dart:convert';

import '../../domain/entities/actuator_command.dart';
import '../../domain/entities/telemetry_message.dart';
import '../../../streaming/domain/entities/motion_event.dart';

/// DTO for packaging & unpacking WebRTC DataChannel JSON messages (Task 2.2).
/// Enforces message structure validation and payload boundaries.
class ControlProtocolDto {
  const ControlProtocolDto._();

  static const String typeCommand = 'COMMAND';
  static const String typeTelemetry = 'TELEMETRY';
  static const String typeMotionEvent = 'MOTION_EVENT';

  static const String actionToggleTorch = 'TOGGLE_TORCH';
  static const String actionSwitchCamera = 'SWITCH_CAMERA';
  static const String actionSetZoom = 'SET_ZOOM';
  static const String actionTriggerSiren = 'TRIGGER_SIREN';

  /// Serializes an [ActuatorCommand] to standard JSON map.
  static Map<String, dynamic> commandToJson(ActuatorCommand command) {
    String action;
    dynamic payload = command.payload;

    switch (command.type) {
      case ActuatorType.torch:
        action = actionToggleTorch;
        payload = {'enabled': command.payload is bool ? command.payload : true};
        break;
      case ActuatorType.cameraSwitch:
        action = actionSwitchCamera;
        payload = <String, dynamic>{};
        break;
      case ActuatorType.zoom:
        action = actionSetZoom;
        payload = {
          'zoomFactor':
              command.payload is num ? (command.payload as num).toDouble() : 1.0,
        };
        break;
      case ActuatorType.siren:
        action = actionTriggerSiren;
        payload = {'enabled': command.payload is bool ? command.payload : true};
        break;
    }

    return {
      'type': typeCommand,
      'action': action,
      'payload': payload,
      'targetNodeId': command.targetNodeId,
      'timestamp': command.issuedAt.toIso8601String(),
    };
  }

  /// Deserializes a JSON map into an [ActuatorCommand], returning null if malformed.
  static ActuatorCommand? commandFromJson(
    Map<String, dynamic> json, {
    String defaultNodeId = 'edge-node',
  }) {
    final type = json['type'] as String?;
    if (type != typeCommand) return null;

    final action = json['action'] as String?;
    if (action == null) return null;

    final rawTargetId = (json['targetNodeId'] as String?)?.trim();
    final targetNodeId = (rawTargetId != null && rawTargetId.isNotEmpty && rawTargetId.length <= 128)
        ? rawTargetId
        : defaultNodeId;
    final rawTimestamp = json['timestamp'] as String?;
    final issuedAt = rawTimestamp != null
        ? DateTime.tryParse(rawTimestamp) ?? DateTime.now()
        : DateTime.now();

    final payload = json['payload'];

    switch (action) {
      case actionToggleTorch:
        final enabled = payload is Map ? (payload['enabled'] as bool? ?? true) : true;
        return ActuatorCommand(
          targetNodeId: targetNodeId,
          type: ActuatorType.torch,
          payload: enabled,
          issuedAt: issuedAt,
        );

      case actionSwitchCamera:
        return ActuatorCommand(
          targetNodeId: targetNodeId,
          type: ActuatorType.cameraSwitch,
          payload: null,
          issuedAt: issuedAt,
        );

      case actionSetZoom:
        double zoom = 1.0;
        if (payload is Map && payload['zoomFactor'] is num) {
          final rawZoom = (payload['zoomFactor'] as num).toDouble();
          if (rawZoom.isFinite && !rawZoom.isNaN) {
            zoom = rawZoom.clamp(1.0, 10.0);
          }
        }
        return ActuatorCommand(
          targetNodeId: targetNodeId,
          type: ActuatorType.zoom,
          payload: zoom,
          issuedAt: issuedAt,
        );

      case actionTriggerSiren:
        final enabled = payload is Map ? (payload['enabled'] as bool? ?? true) : true;
        return ActuatorCommand(
          targetNodeId: targetNodeId,
          type: ActuatorType.siren,
          payload: enabled,
          issuedAt: issuedAt,
        );

      default:
        return null;
    }
  }

  /// Serializes a [TelemetryMessage] to standard JSON map.
  static Map<String, dynamic> telemetryToJson(TelemetryMessage message) {
    return {
      'type': typeTelemetry,
      'nodeId': message.nodeId,
      'timestamp': message.timestamp.toIso8601String(),
      'batteryLevel': message.batteryLevel,
      'isCharging': message.isCharging,
      'thermalState': message.thermalState,
      'temperatureCelsius': message.temperatureCelsius,
      'torchActive': message.torchActive,
      'currentFacing': message.currentFacing,
      'zoomLevel': message.zoomLevel,
      'isWakelockActive': message.isWakelockActive,
      if (message.lastNotice != null) 'lastNotice': message.lastNotice,
    };
  }

  /// Deserializes a JSON map into a [TelemetryMessage], returning null if malformed.
  static TelemetryMessage? telemetryFromJson(
    Map<String, dynamic> json, {
    String defaultNodeId = 'edge-node',
  }) {
    final type = json['type'] as String?;
    if (type != typeTelemetry) return null;

    final nodeId = (json['nodeId'] as String?) ?? defaultNodeId;
    final rawTimestamp = json['timestamp'] as String?;
    final timestamp = rawTimestamp != null
        ? DateTime.tryParse(rawTimestamp) ?? DateTime.now()
        : DateTime.now();

    final batteryLevel = (json['batteryLevel'] as num?)?.toInt() ?? 100;
    final isCharging = json['isCharging'] as bool? ?? false;
    final thermalState = json['thermalState'] as String? ?? 'nominal';
    final temp = (json['temperatureCelsius'] as num?)?.toDouble() ?? 35.0;
    final torchActive = json['torchActive'] as bool? ?? false;
    final currentFacing = json['currentFacing'] as String? ?? 'back';
    final zoomLevel = (json['zoomLevel'] as num?)?.toDouble() ?? 1.0;
    final isWakelockActive = json['isWakelockActive'] as bool? ?? true;
    final lastNotice = json['lastNotice'] as String?;

    return TelemetryMessage(
      nodeId: nodeId,
      timestamp: timestamp,
      batteryLevel: batteryLevel,
      isCharging: isCharging,
      temperatureCelsius: temp,
      isWakelockActive: isWakelockActive,
      thermalState: thermalState,
      torchActive: torchActive,
      currentFacing: currentFacing,
      zoomLevel: zoomLevel,
      lastNotice: lastNotice,
    );
  }

  /// Serializes a [MotionEvent] to standard JSON map.
  static Map<String, dynamic> motionToJson(MotionEvent event) {
    return {
      'type': typeMotionEvent,
      'nodeId': event.nodeId,
      'timestamp': event.timestamp.toIso8601String(),
      'changeRatio': event.changeRatio,
      'changedPixels': event.changedPixels,
      'totalSampledPixels': event.totalSampledPixels,
      'isTriggered': event.isTriggered,
    };
  }

  /// Deserializes a [MotionEvent] from standard JSON map.
  static MotionEvent? motionFromJson(
    Map<String, dynamic> json, {
    String defaultNodeId = 'edge-node',
  }) {
    final nodeId = json['nodeId'] as String? ?? defaultNodeId;
    final timestampStr = json['timestamp'] as String?;
    final timestamp = timestampStr != null
        ? DateTime.tryParse(timestampStr) ?? DateTime.now()
        : DateTime.now();
    final changeRatio = (json['changeRatio'] as num?)?.toDouble() ?? 0.0;
    final changedPixels = json['changedPixels'] as int? ?? 0;
    final totalSampledPixels = json['totalSampledPixels'] as int? ?? 0;
    final isTriggered = json['isTriggered'] as bool? ?? false;

    return MotionEvent(
      nodeId: nodeId,
      timestamp: timestamp,
      changeRatio: changeRatio,
      changedPixels: changedPixels,
      totalSampledPixels: totalSampledPixels,
      isTriggered: isTriggered,
    );
  }

  /// Parses a raw text message safely with 64KB DoS boundary protection.
  static Map<String, dynamic>? parseRawJson(String rawText, {int maxBytes = 65536}) {
    if (rawText.length > maxBytes) return null;
    try {
      final decoded = jsonDecode(rawText);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } catch (_) {}
    return null;
  }
}
