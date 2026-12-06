import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/constants/app_constants.dart';
import 'core/di/injection.dart';
import 'core/theme/sentinel_theme.dart';
import 'features/app_role/presentation/cubit/app_role_cubit.dart';
import 'features/app_role/presentation/screens/shell_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const OpenSentinelApp());
}

class OpenSentinelApp extends StatelessWidget {
  const OpenSentinelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppRoleCubit>(
      create: (_) => getIt<AppRoleCubit>(),
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: SentinelTheme.darkTheme,
        home: const ShellScreen(),
      ),
    );
  }
}
