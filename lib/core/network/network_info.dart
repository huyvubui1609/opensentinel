import 'dart:io';
import 'package:injectable/injectable.dart';
import 'package:network_info_plus/network_info_plus.dart' as nip;

abstract class NetworkInfo {
  Future<String?> getLocalIpAddress();
  Future<bool> isConnected();
}

@LazySingleton(as: NetworkInfo)
class NetworkInfoImpl implements NetworkInfo {
  final nip.NetworkInfo _networkInfo = nip.NetworkInfo();

  @override
  Future<String?> getLocalIpAddress() async {
    try {
      final wifiIp = await _networkInfo.getWifiIP();
      if (wifiIp != null && wifiIp.isNotEmpty && wifiIp != '0.0.0.0') {
        return wifiIp;
      }
    } catch (_) {
      // Fallback to local network interfaces below
    }

    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      for (final interface in interfaces) {
        for (final addr in interface.addresses) {
          if (!addr.isLoopback && addr.address.isNotEmpty) {
            return addr.address;
          }
        }
      }
    } catch (_) {
      // Fallback to localhost
    }

    // shortcut: returns localhost if no active network interface found, upgrade when multi-adapter routing is added
    return '127.0.0.1';
  }

  @override
  Future<bool> isConnected() async {
    final ip = await getLocalIpAddress();
    return ip != null && ip != '127.0.0.1';
  }
}
