import 'package:flutter_test/flutter_test.dart';
import 'package:opensentinel/core/platform/platform_detector.dart';

class MockCustomPlatformDetector implements PlatformDetector {
  final bool _isAndroid;
  final bool _isWindows;
  final bool _isWeb;

  MockCustomPlatformDetector({
    bool isAndroid = false,
    bool isWindows = false,
    bool isWeb = false,
  })  : _isAndroid = isAndroid,
        _isWindows = isWindows,
        _isWeb = isWeb;

  @override
  bool get isAndroid => _isAndroid;

  @override
  bool get isWindows => _isWindows;

  @override
  bool get isWeb => _isWeb;

  @override
  bool get isIos => false;

  @override
  bool get isMacOs => false;

  @override
  bool get isLinux => false;

  @override
  PlatformRole get defaultRole {
    if (isWeb) return PlatformRole.fieldMonitor;
    if (isAndroid) return PlatformRole.edgeNode;
    if (isWindows) return PlatformRole.commandCenter;
    return PlatformRole.commandCenter;
  }

  @override
  String get platformName {
    if (isWeb) return 'Web Browser';
    if (isAndroid) return 'Android';
    if (isWindows) return 'Windows Desktop';
    return 'Unknown Platform';
  }
}

void main() {
  group('PlatformDetector Role Resolution', () {
    test('Android resolves to edgeNode', () {
      final detector = MockCustomPlatformDetector(isAndroid: true);
      expect(detector.defaultRole, equals(PlatformRole.edgeNode));
      expect(detector.platformName, equals('Android'));
    });

    test('Windows resolves to commandCenter', () {
      final detector = MockCustomPlatformDetector(isWindows: true);
      expect(detector.defaultRole, equals(PlatformRole.commandCenter));
      expect(detector.platformName, equals('Windows Desktop'));
    });

    test('Web resolves to fieldMonitor', () {
      final detector = MockCustomPlatformDetector(isWeb: true);
      expect(detector.defaultRole, equals(PlatformRole.fieldMonitor));
      expect(detector.platformName, equals('Web Browser'));
    });

    test('Live PlatformDetectorImpl executes without exceptions', () {
      const detector = PlatformDetectorImpl();
      expect(detector.platformName, isNotEmpty);
      expect(
        detector.defaultRole,
        isIn([
          PlatformRole.edgeNode,
          PlatformRole.commandCenter,
          PlatformRole.fieldMonitor,
        ]),
      );
    });
  });
}
