import 'package:flutter_test/flutter_test.dart';
import 'package:opensentinel/core/platform/platform_detector.dart';
import 'package:opensentinel/features/app_role/presentation/cubit/app_role_cubit.dart';

class StubDetector implements PlatformDetector {
  final PlatformRole stubRole;
  final String stubName;

  StubDetector(this.stubRole, this.stubName);

  @override
  bool get isAndroid => stubRole == PlatformRole.edgeNode;

  @override
  bool get isIos => false;

  @override
  bool get isLinux => false;

  @override
  bool get isMacOs => false;

  @override
  bool get isWeb => stubRole == PlatformRole.fieldMonitor;

  @override
  bool get isWindows => stubRole == PlatformRole.commandCenter;

  @override
  PlatformRole get defaultRole => stubRole;

  @override
  String get platformName => stubName;
}

void main() {
  group('AppRoleCubit Tests', () {
    test('initial state matches detected role', () {
      final detector = StubDetector(PlatformRole.edgeNode, 'Android');
      final cubit = AppRoleCubit(detector);

      expect(cubit.state.activeRole, equals(PlatformRole.edgeNode));
      expect(cubit.state.detectedRole, equals(PlatformRole.edgeNode));
      expect(cubit.state.isAutoDetected, isTrue);
      expect(cubit.state.platformName, equals('Android'));
    });

    test('switchRole changes activeRole and updates isAutoDetected', () {
      final detector = StubDetector(PlatformRole.edgeNode, 'Android');
      final cubit = AppRoleCubit(detector);

      cubit.switchRole(PlatformRole.commandCenter);
      expect(cubit.state.activeRole, equals(PlatformRole.commandCenter));
      expect(cubit.state.isAutoDetected, isFalse);

      cubit.switchRole(PlatformRole.edgeNode);
      expect(cubit.state.activeRole, equals(PlatformRole.edgeNode));
      expect(cubit.state.isAutoDetected, isTrue);
    });

    test('resetToDefault resets manual override back to detected role', () {
      final detector = StubDetector(
        PlatformRole.commandCenter,
        'Windows Desktop',
      );
      final cubit = AppRoleCubit(detector);

      cubit.switchRole(PlatformRole.fieldMonitor);
      expect(cubit.state.activeRole, equals(PlatformRole.fieldMonitor));
      expect(cubit.state.isAutoDetected, isFalse);

      cubit.resetToDefault();
      expect(cubit.state.activeRole, equals(PlatformRole.commandCenter));
      expect(cubit.state.isAutoDetected, isTrue);
    });
  });
}
