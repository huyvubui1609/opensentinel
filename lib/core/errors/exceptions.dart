class AppException implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, [this.code]);

  @override
  String toString() => 'AppException: $message (code: $code)';
}

class NetworkException extends AppException {
  const NetworkException(super.message, [super.code]);
}

class HardwareException extends AppException {
  const HardwareException(super.message, [super.code]);
}
