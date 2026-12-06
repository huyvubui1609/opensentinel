import 'package:flutter_test/flutter_test.dart';
import 'package:opensentinel/core/di/injection.dart';
import 'package:opensentinel/features/app_role/presentation/cubit/app_role_cubit.dart';
import 'package:opensentinel/main.dart';

void main() {
  setUpAll(() async {
    if (!getIt.isRegistered<AppRoleCubit>()) {
      await configureDependencies();
    }
  });

  testWidgets('OpenSentinel startup and HUD smoke test', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const OpenSentinelApp());
    await tester.pumpAndSettle();

    expect(find.text('OPEN SENTINEL'), findsOneWidget);
    expect(find.text('TACTICAL SYSTEM'), findsOneWidget);
  });
}
