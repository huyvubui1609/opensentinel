import '../entities/actuator_command.dart';
import '../entities/telemetry_message.dart';

/// Contract for WebRTC DataChannel remote control and device telemetry (NFR-06).
abstract class ITelemetryRepository {
  Future<void> sendTelemetry(TelemetryMessage message);
  Future<void> sendCommand(ActuatorCommand command);
  Stream<TelemetryMessage> get telemetryStream;
  Stream<ActuatorCommand> get commandStream;
}

typedef TelemetryRepository = ITelemetryRepository;
