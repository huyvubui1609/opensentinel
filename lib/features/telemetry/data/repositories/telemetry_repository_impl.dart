import 'dart:async';

import 'package:injectable/injectable.dart';

import '../../../../core/utils/app_logger.dart';
import '../../domain/entities/actuator_command.dart';
import '../../domain/entities/telemetry_message.dart';
import '../../domain/repositories/telemetry_repository.dart';
import '../datasources/data_channel_manager.dart';
import '../dtos/control_protocol_dto.dart';

/// Concrete implementation of ITelemetryRepository over WebRTC DataChannel (Task 2.2).
@LazySingleton(as: ITelemetryRepository)
class TelemetryRepositoryImpl implements ITelemetryRepository {
  final DataChannelManager _dataChannelManager;
  final StreamController<TelemetryMessage> _telemetryController =
      StreamController<TelemetryMessage>.broadcast();
  final StreamController<ActuatorCommand> _commandController =
      StreamController<ActuatorCommand>.broadcast();

  StreamSubscription? _managerSub;

  TelemetryRepositoryImpl(this._dataChannelManager) {
    _initListener();
  }

  void _initListener() {
    _managerSub = _dataChannelManager.messageStream.listen((json) {
      final type = json['type'] as String?;
      if (type == ControlProtocolDto.typeCommand) {
        final command = ControlProtocolDto.commandFromJson(json);
        if (command != null) {
          _commandController.add(command);
          AppLogger.i('TelemetryRepository: Received ActuatorCommand ${command.type.name}');
        }
      } else if (type == ControlProtocolDto.typeTelemetry) {
        final telemetry = ControlProtocolDto.telemetryFromJson(json);
        if (telemetry != null) {
          _telemetryController.add(telemetry);
        }
      }
    });
  }

  @override
  Stream<ActuatorCommand> get commandStream => _commandController.stream;

  @override
  Stream<TelemetryMessage> get telemetryStream => _telemetryController.stream;

  @override
  Future<void> sendCommand(ActuatorCommand command) async {
    final payload = ControlProtocolDto.commandToJson(command);
    final success = _dataChannelManager.sendJson(payload);
    if (success) {
      AppLogger.i('TelemetryRepository: Sent ActuatorCommand ${command.type.name}');
    } else {
      AppLogger.w('TelemetryRepository: Failed to send ActuatorCommand ${command.type.name} (DataChannel not open)');
    }
  }

  @override
  Future<void> sendTelemetry(TelemetryMessage message) async {
    final payload = ControlProtocolDto.telemetryToJson(message);
    _dataChannelManager.sendJson(payload);
  }

  Future<void> dispose() async {
    await _managerSub?.cancel();
    await _telemetryController.close();
    await _commandController.close();
  }
}
