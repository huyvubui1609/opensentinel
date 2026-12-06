import 'package:injectable/injectable.dart';

import '../entities/actuator_command.dart';
import '../repositories/telemetry_repository.dart';

@lazySingleton
class SendActuatorCommandUseCase {
  final ITelemetryRepository _repository;

  const SendActuatorCommandUseCase(this._repository);

  Future<void> execute(ActuatorCommand command) =>
      _repository.sendCommand(command);
}
