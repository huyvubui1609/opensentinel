import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/actuator_command.dart';
import '../../domain/repositories/telemetry_repository.dart';
import 'hardware_actuator_data_source.dart';

/// Background service running on Android Edge Node to execute remote commands and report periodic telemetry (Task 2.3).
@lazySingleton
class EdgeNodeTelemetryService {
  final HardwareActuatorDataSource _actuatorDataSource;
  final ITelemetryRepository _telemetryRepository;

  Timer? _telemetryTimer;
  StreamSubscription? _commandSub;
  String _nodeId = 'edge-node';

  EdgeNodeTelemetryService(
    this._actuatorDataSource,
    this._telemetryRepository,
  );

  /// Starts listening for remote commands and broadcasting periodic telemetry every 3s.
  void start({String nodeId = 'edge-node'}) {
    stop();
    _nodeId = nodeId;
    AppLogger.i('EdgeNodeTelemetryService started for node: $_nodeId');

    // 1. Listen for incoming actuator commands from Command Center
    _commandSub = _telemetryRepository.commandStream.listen(_handleIncomingCommand);

    // 2. Broadcast initial telemetry
    _broadcastCurrentTelemetry();

    // 3. Periodic telemetry report loop (every 3 seconds)
    _telemetryTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _broadcastCurrentTelemetry();
    });
  }

  Future<void> _handleIncomingCommand(ActuatorCommand command) async {
    AppLogger.i('Executing remote actuator command: ${command.type.name}');

    try {
      switch (command.type) {
        case ActuatorType.torch:
          final enabled = command.payload is bool ? command.payload as bool : true;
          await _actuatorDataSource.setTorch(enabled);
          break;

        case ActuatorType.cameraSwitch:
          await _actuatorDataSource.switchCamera();
          break;

        case ActuatorType.zoom:
          final factor = command.payload is num ? (command.payload as num).toDouble() : 1.0;
          await _actuatorDataSource.setZoom(factor);
          break;

        case ActuatorType.siren:
          final enabled = command.payload is bool ? command.payload as bool : true;
          await _actuatorDataSource.triggerSiren(enabled);
          break;
      }
    } catch (e) {
      AppLogger.w('Unexpected error processing command ${command.type.name}: $e');
    }

    // Immediately notify Command Center of updated state
    await _broadcastCurrentTelemetry();
  }

  Future<void> _broadcastCurrentTelemetry() async {
    try {
      final telemetry = await _actuatorDataSource.readDeviceTelemetry(nodeId: _nodeId);
      await _telemetryRepository.sendTelemetry(telemetry);
    } catch (e) {
      AppLogger.w('Failed to broadcast telemetry: $e');
    }
  }

  /// Stops telemetry loops and silences any active emergency alarms.
  void stop() {
    _telemetryTimer?.cancel();
    _telemetryTimer = null;
    _commandSub?.cancel();
    _commandSub = null;
    _actuatorDataSource.triggerSiren(false);
    AppLogger.i('EdgeNodeTelemetryService stopped.');
  }

  void dispose() {
    stop();
    _actuatorDataSource.dispose();
  }
}
