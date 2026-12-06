import 'dart:math' as math;
import '../../../../core/constants/app_constants.dart';

/// Proximity category based on BLE RSSI signal strength (Task 3.1).
enum ProximityRange {
  immediate, // < 1 meter
  near,      // 1 - 2 meters (Pairing eligible: RSSI >= -65 dBm)
  medium,    // 2 - 5 meters
  far,       // > 5 meters
  unknown,
}

/// Computes log-distance path loss estimation and physical proximity thresholds for BLE (Task 3.1).
class BleDistanceEstimator {
  BleDistanceEstimator._();

  /// Estimates physical distance in meters using the standard Log-Distance Path Loss model:
  /// d = 10 ^ ((txPower - rssi) / (10 * n))
  /// - [txPower]: Measured RSSI at 1 meter distance (calibrated default: -59 dBm).
  /// - [pathLossExponent]: Environmental attenuation coefficient (n=2.0 for free space/light indoor).
  static double estimateDistance({
    required int rssi,
    int txPower = -59,
    double pathLossExponent = 2.0,
  }) {
    if (rssi == 0) return -1.0; // Invalid / unavailable reading
    final ratio = (txPower - rssi) / (10.0 * pathLossExponent);
    final distance = math.pow(10.0, ratio).toDouble();
    // Clamp to realistic surveillance sensor range [0.1m - 50.0m]
    return distance.clamp(0.1, 50.0);
  }

  /// Determines if an Edge Node is within physical proximity (< 2m, RSSI >= -65 dBm) for physical pairing.
  static bool isWithinProximity({
    required int rssi,
    int threshold = AppConstants.proximityRssiThreshold,
  }) {
    return rssi >= threshold;
  }

  /// Classifies RSSI into tactical proximity zones.
  static ProximityRange classifyRange(int rssi) {
    if (rssi == 0) return ProximityRange.unknown;
    if (rssi >= -55) return ProximityRange.immediate;
    if (rssi >= AppConstants.proximityRssiThreshold) return ProximityRange.near;
    if (rssi >= -80) return ProximityRange.medium;
    return ProximityRange.far;
  }

  /// Returns a tactical HUD formatted distance indicator.
  static String formatProximity(int rssi) {
    final range = classifyRange(rssi);
    final dist = estimateDistance(rssi: rssi);
    switch (range) {
      case ProximityRange.immediate:
        return 'IMMEDIATE (~${dist.toStringAsFixed(1)}m)';
      case ProximityRange.near:
        return 'PROXIMITY NEAR (~${dist.toStringAsFixed(1)}m)';
      case ProximityRange.medium:
        return 'MEDIUM RANGE (~${dist.toStringAsFixed(1)}m)';
      case ProximityRange.far:
        return 'FAR (~${dist.toStringAsFixed(1)}m)';
      case ProximityRange.unknown:
        return 'UNKNOWN';
    }
  }
}
