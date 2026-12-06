import '../entities/actuator_command.dart';
import '../entities/telemetry_message.dart';
import '../../../streaming/domain/entities/motion_event.dart';

/// Contract for WebRTC DataChannel remote control and device telemetry (NFR-06).
abstract class ITelemetryRepository {
  Future<void> sendTelemetry(TelemetryMessage message);
  Future<void> sendCommand(ActuatorCommand command);
  Future<void> sendMotionEvent(MotionEvent event);
  Stream<TelemetryMessage> get telemetryStream;
  Stream<ActuatorCommand> get commandStream;
  Stream<MotionEvent> get motionEventStream;
}

typedef TelemetryRepository = ITelemetryRepository;
