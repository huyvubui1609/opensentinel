import 'package:injectable/injectable.dart';

import '../entities/telemetry_message.dart';
import '../repositories/telemetry_repository.dart';

@lazySingleton
class ListenTelemetryUseCase {
  final ITelemetryRepository _repository;

  const ListenTelemetryUseCase(this._repository);

  Stream<TelemetryMessage> execute() => _repository.telemetryStream;
}
