import 'package:injectable/injectable.dart';

import '../entities/actuator_command.dart';
import '../repositories/telemetry_repository.dart';

@lazySingleton
class ListenActuatorCommandsUseCase {
  final ITelemetryRepository _repository;

  const ListenActuatorCommandsUseCase(this._repository);

  Stream<ActuatorCommand> execute() => _repository.commandStream;
}
