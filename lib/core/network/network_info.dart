import 'package:injectable/injectable.dart';

abstract class NetworkInfo {
  Future<String?> getLocalIpAddress();
  Future<bool> isConnected();
}

@LazySingleton(as: NetworkInfo)
class NetworkInfoImpl implements NetworkInfo {
  @override
  Future<String?> getLocalIpAddress() async {
    // shortcut: returns localhost placeholder until socket network discovery is connected in Phase 1
    return '127.0.0.1';
  }

  @override
  Future<bool> isConnected() async {
    return true;
  }
}
