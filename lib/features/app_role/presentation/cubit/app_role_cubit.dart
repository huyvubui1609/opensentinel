import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/platform/platform_detector.dart';
import '../../../../core/utils/app_logger.dart';
import 'app_role_state.dart';

@injectable
class AppRoleCubit extends Cubit<AppRoleState> {
  AppRoleCubit(PlatformDetector platformDetector)
    : super(AppRoleState.initial(platformDetector)) {
    AppLogger.i(
      'AppRoleCubit initialized with role: ${state.activeRole.name} on ${state.platformName}',
    );
  }

  void switchRole(PlatformRole role) {
    AppLogger.i(
      'Switching operational role from ${state.activeRole.name} to ${role.name}',
    );
    emit(
      state.copyWith(
        activeRole: role,
        isAutoDetected: role == state.detectedRole,
      ),
    );
  }

  void resetToDefault() {
    AppLogger.i(
      'Resetting role to detected default: ${state.detectedRole.name}',
    );
    emit(state.copyWith(activeRole: state.detectedRole, isAutoDetected: true));
  }
}
