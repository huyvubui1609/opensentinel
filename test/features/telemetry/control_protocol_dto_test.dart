import 'package:flutter_test/flutter_test.dart';
import 'package:opensentinel/features/telemetry/data/dtos/control_protocol_dto.dart';
import 'package:opensentinel/features/telemetry/domain/entities/actuator_command.dart';
import 'package:opensentinel/features/telemetry/domain/entities/telemetry_message.dart';

void main() {
  group('ControlProtocolDto Tests', () {
    test('commandToJson serializes torch command properly', () {
      final cmd = ActuatorCommand(
        targetNodeId: 'node-1',
        type: ActuatorType.torch,
        payload: true,
        issuedAt: DateTime.now(),
      );

      final json = ControlProtocolDto.commandToJson(cmd);

      expect(json['type'], 'COMMAND');
      expect(json['action'], 'TOGGLE_TORCH');
      expect(json['payload']['enabled'], isTrue);
      expect(json['targetNodeId'], 'node-1');
      expect(json['timestamp'], isNotNull);
    });

    test('commandToJson serializes cameraSwitch, zoom and siren commands', () {
      final now = DateTime.now();
      final switchCmd = ActuatorCommand(
        targetNodeId: 'node-1',
        type: ActuatorType.cameraSwitch,
        payload: null,
        issuedAt: now,
      );
      final switchJson = ControlProtocolDto.commandToJson(switchCmd);
      expect(switchJson['action'], 'SWITCH_CAMERA');

      final zoomCmd = ActuatorCommand(
        targetNodeId: 'node-1',
        type: ActuatorType.zoom,
        payload: 2.5,
        issuedAt: now,
      );
      final zoomJson = ControlProtocolDto.commandToJson(zoomCmd);
      expect(zoomJson['action'], 'SET_ZOOM');
      expect(zoomJson['payload']['zoomFactor'], 2.5);

      final sirenCmd = ActuatorCommand(
        targetNodeId: 'node-1',
        type: ActuatorType.siren,
        payload: true,
        issuedAt: now,
      );
      final sirenJson = ControlProtocolDto.commandToJson(sirenCmd);
      expect(sirenJson['action'], 'TRIGGER_SIREN');
      expect(sirenJson['payload']['enabled'], isTrue);
    });

    test('commandFromJson deserializes valid commands', () {
      final jsonTorch = {
        'type': 'COMMAND',
        'action': 'TOGGLE_TORCH',
        'payload': {'enabled': false},
        'targetNodeId': 'node-88',
      };
      final cmdTorch = ControlProtocolDto.commandFromJson(jsonTorch);
      expect(cmdTorch, isNotNull);
      expect(cmdTorch!.type, ActuatorType.torch);
      expect(cmdTorch.payload, isFalse);
      expect(cmdTorch.targetNodeId, 'node-88');

      final jsonZoom = {
        'type': 'COMMAND',
        'action': 'SET_ZOOM',
        'payload': {'zoomFactor': 3.0},
        'targetNodeId': 'node-88',
      };
      final cmdZoom = ControlProtocolDto.commandFromJson(jsonZoom);
      expect(cmdZoom, isNotNull);
      expect(cmdZoom!.type, ActuatorType.zoom);
      expect(cmdZoom.payload, 3.0);
    });

    test('commandFromJson validates and clamps zoom factor boundaries', () {
      final jsonHighZoom = {
        'type': 'COMMAND',
        'action': 'SET_ZOOM',
        'payload': {'zoomFactor': 99.0},
      };
      final cmdHigh = ControlProtocolDto.commandFromJson(jsonHighZoom);
      expect(cmdHigh!.payload, 10.0);

      final jsonLowZoom = {
        'type': 'COMMAND',
        'action': 'SET_ZOOM',
        'payload': {'zoomFactor': -5.0},
      };
      final cmdLow = ControlProtocolDto.commandFromJson(jsonLowZoom);
      expect(cmdLow!.payload, 1.0);

      final jsonNanZoom = {
        'type': 'COMMAND',
        'action': 'SET_ZOOM',
        'payload': {'zoomFactor': double.nan},
      };
      final cmdNan = ControlProtocolDto.commandFromJson(jsonNanZoom);
      expect(cmdNan!.payload, 1.0);
    });

    test('commandFromJson returns null for unknown action or invalid type', () {
      expect(
        ControlProtocolDto.commandFromJson({'type': 'OTHER', 'action': 'TOGGLE_TORCH'}),
        isNull,
      );
      expect(
        ControlProtocolDto.commandFromJson({'type': 'COMMAND', 'action': 'UNKNOWN'}),
        isNull,
      );
    });

    test('telemetryToJson and telemetryFromJson preserve all telemetry fields', () {
      final now = DateTime.now();
      final msg = TelemetryMessage(
        nodeId: 'sentinel-cam-1',
        timestamp: now,
        batteryLevel: 85,
        isCharging: true,
        temperatureCelsius: 38.5,
        isWakelockActive: true,
        thermalState: 'fair',
        torchActive: true,
        currentFacing: 'back',
        zoomLevel: 2.0,
        lastNotice: 'Camera vendor rejected Flash while streaming',
      );

      final json = ControlProtocolDto.telemetryToJson(msg);
      expect(json['type'], 'TELEMETRY');
      expect(json['nodeId'], 'sentinel-cam-1');
      expect(json['batteryLevel'], 85);
      expect(json['isCharging'], isTrue);
      expect(json['thermalState'], 'fair');
      expect(json['torchActive'], isTrue);
      expect(json['currentFacing'], 'back');
      expect(json['zoomLevel'], 2.0);
      expect(
        json['lastNotice'],
        'Camera vendor rejected Flash while streaming',
      );

      final deserialized = ControlProtocolDto.telemetryFromJson(json);
      expect(deserialized, isNotNull);
      expect(deserialized!.nodeId, 'sentinel-cam-1');
      expect(deserialized.batteryLevel, 85);
      expect(deserialized.isCharging, isTrue);
      expect(deserialized.thermalState, 'fair');
      expect(deserialized.torchActive, isTrue);
      expect(deserialized.currentFacing, 'back');
      expect(deserialized.zoomLevel, 2.0);
      expect(
        deserialized.lastNotice,
        'Camera vendor rejected Flash while streaming',
      );
    });

    test('parseRawJson provides 64KB DoS boundary protection', () {
      const validSmallJson = '{"type":"COMMAND","action":"TOGGLE_TORCH"}';
      expect(ControlProtocolDto.parseRawJson(validSmallJson), isNotNull);

      // Oversized string exceeding 64KB limit
      final hugeString = '{"type":"COMMAND","dummy":"${'A' * 66000}"}';
      expect(ControlProtocolDto.parseRawJson(hugeString), isNull);

      // Malformed JSON returns null safely without exception
      expect(ControlProtocolDto.parseRawJson('{malformed json!'), isNull);
    });
  });
}
