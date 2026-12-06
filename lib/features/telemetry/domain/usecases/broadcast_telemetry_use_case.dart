import 'package:injectable/injectable.dart';

import '../entities/telemetry_message.dart';
import '../repositories/telemetry_repository.dart';

@lazySingleton
class BroadcastTelemetryUseCase {
  final ITelemetryRepository _repository;

  const BroadcastTelemetryUseCase(this._repository);

  Future<void> execute(TelemetryMessage message) =>
      _repository.sendTelemetry(message);
}
