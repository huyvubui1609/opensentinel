import 'package:equatable/equatable.dart';
import '../../../../core/platform/platform_detector.dart';

class AppRoleState extends Equatable {
  final PlatformRole activeRole;
  final PlatformRole detectedRole;
  final bool isAutoDetected;
  final String platformName;

  const AppRoleState({
    required this.activeRole,
    required this.detectedRole,
    required this.isAutoDetected,
    required this.platformName,
  });

  factory AppRoleState.initial(PlatformDetector detector) {
    final role = detector.defaultRole;
    return AppRoleState(
      activeRole: role,
      detectedRole: role,
      isAutoDetected: true,
      platformName: detector.platformName,
    );
  }

  AppRoleState copyWith({
    PlatformRole? activeRole,
    PlatformRole? detectedRole,
    bool? isAutoDetected,
    String? platformName,
  }) {
    return AppRoleState(
      activeRole: activeRole ?? this.activeRole,
      detectedRole: detectedRole ?? this.detectedRole,
      isAutoDetected: isAutoDetected ?? this.isAutoDetected,
      platformName: platformName ?? this.platformName,
    );
  }

  @override
  List<Object?> get props => [
    activeRole,
    detectedRole,
    isAutoDetected,
    platformName,
  ];
}
