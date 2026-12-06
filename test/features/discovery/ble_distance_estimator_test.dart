import 'package:flutter_test/flutter_test.dart';
import 'package:opensentinel/core/constants/app_constants.dart';
import 'package:opensentinel/features/discovery/domain/services/ble_distance_estimator.dart';

void main() {
  group('BleDistanceEstimator Tests', () {
    test('estimateDistance calculates distance according to Log-Distance Path Loss model', () {
      // At calibrated txPower (-59 dBm), distance should be exactly 1.0 meter
      final at1m = BleDistanceEstimator.estimateDistance(rssi: -59, txPower: -59);
      expect(at1m, closeTo(1.0, 0.05));

      // At stronger RSSI (-45 dBm), distance should be < 1.0 meter (clamped to min 0.1m)
      final closeDist = BleDistanceEstimator.estimateDistance(rssi: -45, txPower: -59);
      expect(closeDist, lessThan(1.0));
      expect(closeDist, greaterThanOrEqualTo(0.1));

      // At -65 dBm (threshold), distance should be approximately 2.0 meters (10^(6/20) = 1.995m)
      final atThreshold = BleDistanceEstimator.estimateDistance(rssi: -65, txPower: -59);
      expect(atThreshold, closeTo(2.0, 0.1));

      // At weak RSSI (-85 dBm), distance should be significantly larger
      final farDist = BleDistanceEstimator.estimateDistance(rssi: -85, txPower: -59);
      expect(farDist, greaterThan(10.0));

      // Invalid reading (rssi == 0) returns -1.0
      expect(BleDistanceEstimator.estimateDistance(rssi: 0), equals(-1.0));
    });

    test('isWithinProximity correctly applies -65 dBm threshold', () {
      // Proximity threshold is -65 dBm per Task 3.1
      expect(AppConstants.proximityRssiThreshold, equals(-65));

      expect(BleDistanceEstimator.isWithinProximity(rssi: -50), isTrue);
      expect(BleDistanceEstimator.isWithinProximity(rssi: -59), isTrue);
      expect(BleDistanceEstimator.isWithinProximity(rssi: -65), isTrue);

      expect(BleDistanceEstimator.isWithinProximity(rssi: -66), isFalse);
      expect(BleDistanceEstimator.isWithinProximity(rssi: -80), isFalse);
    });

    test('classifyRange correctly segments into tactical zones', () {
      expect(BleDistanceEstimator.classifyRange(0), equals(ProximityRange.unknown));
      expect(BleDistanceEstimator.classifyRange(-50), equals(ProximityRange.immediate));
      expect(BleDistanceEstimator.classifyRange(-60), equals(ProximityRange.near));
      expect(BleDistanceEstimator.classifyRange(-65), equals(ProximityRange.near));
      expect(BleDistanceEstimator.classifyRange(-75), equals(ProximityRange.medium));
      expect(BleDistanceEstimator.classifyRange(-85), equals(ProximityRange.far));
    });

    test('formatProximity formats human-readable string for HUD telemetry', () {
      expect(BleDistanceEstimator.formatProximity(0), equals('UNKNOWN'));
      expect(BleDistanceEstimator.formatProximity(-50), contains('IMMEDIATE'));
      expect(BleDistanceEstimator.formatProximity(-60), contains('PROXIMITY NEAR'));
      expect(BleDistanceEstimator.formatProximity(-75), contains('MEDIUM RANGE'));
      expect(BleDistanceEstimator.formatProximity(-85), contains('FAR'));
    });
  });
}
