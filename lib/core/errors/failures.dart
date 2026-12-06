import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure(this.message, [this.code]);

  @override
  List<Object?> get props => [message, code];
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message, [super.code]);
}

class PlatformFailure extends Failure {
  const PlatformFailure(super.message, [super.code]);
}

class HardwareFailure extends Failure {
  const HardwareFailure(super.message, [super.code]);
}
