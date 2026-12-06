import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/sentinel_theme.dart';
import '../../../telemetry/domain/entities/actuator_command.dart';
import '../../../telemetry/domain/entities/telemetry_message.dart';
import '../../../telemetry/domain/usecases/listen_telemetry_use_case.dart';
import '../../../telemetry/domain/usecases/send_actuator_command_use_case.dart';

/// Tactical HUD Hardware Control Toolbar attached to camera viewports (Task 2.4, AGENTS.md Section 3).
/// Allows remote control of Flashlight, Camera Switch, Zoom, and Emergency Siren.
class CameraControlToolbar extends StatefulWidget {
  final String targetNodeId;
  final VoidCallback? onDisconnect;

  const CameraControlToolbar({
    super.key,
    required this.targetNodeId,
    this.onDisconnect,
  });

  @override
  State<CameraControlToolbar> createState() => _CameraControlToolbarState();
}

class _CameraControlToolbarState extends State<CameraControlToolbar> {
  final SendActuatorCommandUseCase _sendCommandUseCase =
      getIt<SendActuatorCommandUseCase>();
  final ListenTelemetryUseCase _listenTelemetryUseCase =
      getIt<ListenTelemetryUseCase>();

  StreamSubscription<TelemetryMessage>? _telemetrySub;

  bool _isTorchOn = false;
  String _currentFacing = 'back';
  double _zoomLevel = 1.0;
  bool _isSirenActive = false;
  int _batteryLevel = 100;
  bool _isCharging = false;
  String? _lastShownNotice;

  @override
  void initState() {
    super.initState();
    _telemetrySub = _listenTelemetryUseCase.execute().listen((msg) {
      if (mounted) {
        // Subtle HUD Toast / SnackBar when vendor camera HAL rejects or limits actuators
        if (msg.lastNotice != null &&
            msg.lastNotice!.isNotEmpty &&
            msg.lastNotice != _lastShownNotice) {
          _lastShownNotice = msg.lastNotice;
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: SentinelTheme.warning,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '[${msg.nodeId}] ${msg.lastNotice!}',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                        color: SentinelTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              backgroundColor: SentinelTheme.surface,
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: const BorderSide(color: SentinelTheme.border),
              ),
            ),
          );
        } else if (msg.lastNotice == null) {
          _lastShownNotice = null;
        }

        setState(() {
          _isTorchOn = msg.torchActive;
          _currentFacing = msg.currentFacing;
          _zoomLevel = msg.zoomLevel;
          _batteryLevel = msg.batteryLevel;
          _isCharging = msg.isCharging;
        });
      }
    });
  }

  @override
  void dispose() {
    _telemetrySub?.cancel();
    super.dispose();
  }

  void _send(ActuatorType type, dynamic payload) {
    _sendCommandUseCase.execute(
      ActuatorCommand(
        targetNodeId: widget.targetNodeId,
        type: type,
        payload: payload,
        issuedAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppConstants.minInteractiveTargetSize + 8,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: SentinelTheme.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: SentinelTheme.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Device Battery Badge
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isCharging
                    ? Icons.battery_charging_full
                    : Icons.battery_std,
                size: 16,
                color: _batteryLevel > 20
                    ? SentinelTheme.primary
                    : SentinelTheme.error,
              ),
              const SizedBox(width: 4),
              Text(
                '$_batteryLevel%',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  color: SentinelTheme.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),
          const VerticalDivider(width: 1, color: SentinelTheme.border),
          const SizedBox(width: 8),

          // Torch Actuator (44x44 target)
          SizedBox(
            width: AppConstants.minInteractiveTargetSize,
            height: AppConstants.minInteractiveTargetSize,
            child: IconButton(
              iconSize: 20,
              tooltip: _isTorchOn ? 'Turn Flashlight OFF' : 'Turn Flashlight ON',
              icon: Icon(
                _isTorchOn ? Icons.flashlight_on : Icons.flashlight_off,
                color: _isTorchOn
                    ? SentinelTheme.primary
                    : SentinelTheme.textMuted,
              ),
              onPressed: () {
                setState(() => _isTorchOn = !_isTorchOn);
                _send(ActuatorType.torch, _isTorchOn);
              },
            ),
          ),

          // Camera Switch Actuator (44x44 target)
          SizedBox(
            width: AppConstants.minInteractiveTargetSize,
            height: AppConstants.minInteractiveTargetSize,
            child: IconButton(
              iconSize: 20,
              tooltip: 'Switch Camera ($_currentFacing)',
              icon: const Icon(
                Icons.cameraswitch,
                color: SentinelTheme.secondary,
              ),
              onPressed: () {
                _send(ActuatorType.cameraSwitch, null);
              },
            ),
          ),

          // Digital Zoom Cycle Actuator (1x, 2x, 3x)
          SizedBox(
            width: AppConstants.minInteractiveTargetSize,
            height: AppConstants.minInteractiveTargetSize,
            child: Tooltip(
              message: 'Cycle Zoom Level (${_zoomLevel.toStringAsFixed(1)}x)',
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(
                    AppConstants.minInteractiveTargetSize,
                    AppConstants.minInteractiveTargetSize,
                  ),
                ),
                onPressed: () {
                  double nextZoom = 1.0;
                  if (_zoomLevel < 1.9) {
                    nextZoom = 2.0;
                  } else if (_zoomLevel < 2.9) {
                    nextZoom = 3.0;
                  } else {
                    nextZoom = 1.0;
                  }
                  setState(() => _zoomLevel = nextZoom);
                  _send(ActuatorType.zoom, nextZoom);
                },
                child: Text(
                  '${_zoomLevel.toStringAsFixed(0)}X',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: SentinelTheme.textPrimary,
                  ),
                ),
              ),
            ),
          ),

          // Emergency Siren Actuator (Crimson Red, 44x44 target)
          SizedBox(
            width: AppConstants.minInteractiveTargetSize,
            height: AppConstants.minInteractiveTargetSize,
            child: IconButton(
              iconSize: 20,
              tooltip: _isSirenActive
                  ? 'SILENCE EMERGENCY SIREN'
                  : 'TRIGGER EMERGENCY SIREN',
              icon: Icon(
                Icons.crisis_alert,
                color: _isSirenActive
                    ? SentinelTheme.error
                    : SentinelTheme.error.withValues(alpha: 0.6),
              ),
              onPressed: () {
                setState(() => _isSirenActive = !_isSirenActive);
                _send(ActuatorType.siren, _isSirenActive);
              },
            ),
          ),

          if (widget.onDisconnect != null) ...[
            const SizedBox(width: 4),
            const VerticalDivider(width: 1, color: SentinelTheme.border),
            const SizedBox(width: 4),
            SizedBox(
              width: AppConstants.minInteractiveTargetSize,
              height: AppConstants.minInteractiveTargetSize,
              child: IconButton(
                iconSize: 20,
                tooltip: 'Disconnect Feed',
                icon: const Icon(Icons.stop, color: SentinelTheme.error),
                onPressed: widget.onDisconnect,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
