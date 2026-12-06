import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/platform/platform_detector.dart';
import '../../../../core/theme/sentinel_theme.dart';
import '../cubit/app_role_cubit.dart';
import '../cubit/app_role_state.dart';
import '../views/command_center_hud_view.dart';
import '../views/edge_node_hud_view.dart';
import '../views/field_monitor_hud_view.dart';

class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppRoleCubit, AppRoleState>(
      builder: (context, state) {
        return Scaffold(
          appBar: _buildAppBar(context, state),
          body: SafeArea(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: _buildRoleView(state.activeRole),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, AppRoleState state) {
    Color roleBadgeColor;
    switch (state.activeRole) {
      case PlatformRole.edgeNode:
        roleBadgeColor = SentinelTheme.primary;
        break;
      case PlatformRole.commandCenter:
        roleBadgeColor = SentinelTheme.secondary;
        break;
      case PlatformRole.fieldMonitor:
        roleBadgeColor = SentinelTheme.warning;
        break;
    }

    return AppBar(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: SentinelTheme.surfaceVariant,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(
              Icons.shield_outlined,
              size: 18,
              color: SentinelTheme.primary,
            ),
          ),
          const SizedBox(width: 10),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'OPEN SENTINEL',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                'TACTICAL SYSTEM',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 9,
                  color: SentinelTheme.textSecondary,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          // Active Role Indicator Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: roleBadgeColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: roleBadgeColor.withValues(alpha: 0.8),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: roleBadgeColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  state.activeRole.displayName.toUpperCase(),
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: roleBadgeColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                  ),
                ),
                if (!state.isAutoDetected) ...[
                  const SizedBox(width: 6),
                  const Text(
                    '(MANUAL)',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      color: SentinelTheme.textMuted,
                      fontSize: 9,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      actions: [
        // Role Switcher Button (Debug / Multi-platform simulation)
        PopupMenuButton<PlatformRole>(
          tooltip: 'Debug Role Switcher',
          icon: const Icon(Icons.swap_horiz, color: SentinelTheme.primary),
          onSelected: (role) {
            context.read<AppRoleCubit>().switchRole(role);
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              enabled: false,
              child: Text(
                'SWITCH OPERATIONAL ROLE',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  color: SentinelTheme.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const PopupMenuDivider(),
            ...PlatformRole.values.map(
              (role) => PopupMenuItem(
                value: role,
                child: Row(
                  children: [
                    Icon(
                      role == state.activeRole
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      size: 16,
                      color: role == state.activeRole
                          ? SentinelTheme.primary
                          : SentinelTheme.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          role.displayName,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontWeight: role == state.activeRole
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: SentinelTheme.textPrimary,
                          ),
                        ),
                        Text(
                          role.description,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 10,
                            color: SentinelTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        IconButton(
          tooltip: 'Reset to auto-detected role',
          icon: const Icon(
            Icons.refresh,
            size: 20,
            color: SentinelTheme.textSecondary,
          ),
          onPressed: () {
            context.read<AppRoleCubit>().resetToDefault();
          },
        ),
        const SizedBox(width: 8),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(color: SentinelTheme.border, height: 1.0),
      ),
    );
  }

  Widget _buildRoleView(PlatformRole role) {
    switch (role) {
      case PlatformRole.edgeNode:
        return const EdgeNodeHudView(key: ValueKey('edge_node'));
      case PlatformRole.commandCenter:
        return const CommandCenterHudView(key: ValueKey('command_center'));
      case PlatformRole.fieldMonitor:
        return const FieldMonitorHudView(key: ValueKey('field_monitor'));
    }
  }
}
