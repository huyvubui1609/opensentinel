import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:opensentinel/features/streaming/data/datasources/webrtc_media_data_source.dart';
import 'package:opensentinel/features/telemetry/data/datasources/hardware_actuator_data_source.dart';

class MockWebRtcMediaDataSource extends Mock
    implements WebRtcMediaDataSource {}

class MockMediaStreamTrack extends Mock implements MediaStreamTrack {}

void main() {
  late MockWebRtcMediaDataSource mockMediaDataSource;
  late MockMediaStreamTrack mockVideoTrack;
  late HardwareActuatorDataSource actuatorDataSource;

  setUp(() {
    mockMediaDataSource = MockWebRtcMediaDataSource();
    mockVideoTrack = MockMediaStreamTrack();
    actuatorDataSource = HardwareActuatorDataSource(mockMediaDataSource);
  });

  tearDown(() {
    actuatorDataSource.dispose();
  });

  group('HardwareActuatorDataSource Tests - Vendor Graceful Degradation', () {
    test('returns false without crash when activeVideoTrack is null', () async {
      when(() => mockMediaDataSource.activeVideoTrack).thenReturn(null);

      final torchResult = await actuatorDataSource.setTorch(true);
      expect(torchResult, isFalse);
      expect(actuatorDataSource.isTorchOn, isFalse);
      expect(actuatorDataSource.lastNotice, 'No active video track');

      final zoomResult = await actuatorDataSource.setZoom(2.0);
      expect(zoomResult, isFalse);
      expect(actuatorDataSource.zoomLevel, 1.0);
      expect(actuatorDataSource.lastNotice, 'No active video track');

      final switchResult = await actuatorDataSource.switchCamera();
      expect(switchResult, isFalse);
      expect(actuatorDataSource.lastNotice, 'No active video track');
    });

    test(
      'handles device without flash gracefully without crash (hasTorch = false)',
      () async {
        when(
          () => mockMediaDataSource.activeVideoTrack,
        ).thenReturn(mockVideoTrack);
        when(() => mockVideoTrack.hasTorch()).thenAnswer((_) async => false);

        final result = await actuatorDataSource.setTorch(true);

        expect(result, isFalse);
        expect(actuatorDataSource.isTorchOn, isFalse);
        expect(
          actuatorDataSource.lastNotice,
          'Flash unsupported on this camera',
        );
      },
    );

    test(
      'handles camera vendor exception when setting torch while streaming',
      () async {
        when(
          () => mockMediaDataSource.activeVideoTrack,
        ).thenReturn(mockVideoTrack);
        when(() => mockVideoTrack.hasTorch()).thenAnswer((_) async => true);
        when(
          () => mockVideoTrack.setTorch(any()),
        ).thenThrow(Exception('CameraAccessException: CAMERA_IN_USE'));

        final result = await actuatorDataSource.setTorch(true);

        expect(result, isFalse);
        expect(actuatorDataSource.isTorchOn, isFalse);
        expect(
          actuatorDataSource.lastNotice,
          'Camera vendor rejected Flash while streaming',
        );
      },
    );

    test('successfully enables torch when supported and clears notice', () async {
      when(
        () => mockMediaDataSource.activeVideoTrack,
      ).thenReturn(mockVideoTrack);
      when(() => mockVideoTrack.hasTorch()).thenAnswer((_) async => true);
      when(() => mockVideoTrack.setTorch(true)).thenAnswer((_) async {});

      final result = await actuatorDataSource.setTorch(true);

      expect(result, isTrue);
      expect(actuatorDataSource.isTorchOn, isTrue);
      expect(actuatorDataSource.lastNotice, isNull);
    });

    test(
      'handles arbitrary obscure vendor custom ROM exception string with default notice',
      () async {
        when(
          () => mockMediaDataSource.activeVideoTrack,
        ).thenReturn(mockVideoTrack);
        when(() => mockVideoTrack.hasTorch()).thenAnswer((_) async => true);
        // Simulating obscure vendor error code from custom ROM
        when(
          () => mockVideoTrack.setTorch(any()),
        ).thenThrow(Exception('E/VendorCameraHAL_v2.1: err=-22 (0xEA)'));

        final result = await actuatorDataSource.setTorch(true);

        expect(result, isFalse);
        expect(actuatorDataSource.isTorchOn, isFalse);
        expect(
          actuatorDataSource.lastNotice,
          'Camera vendor rejected Flash while streaming',
        );
      },
    );

    test('readDeviceTelemetry includes lastNotice in TelemetryMessage', () async {
      when(() => mockMediaDataSource.activeVideoTrack).thenReturn(null);
      await actuatorDataSource.setTorch(true);

      final telemetry = await actuatorDataSource.readDeviceTelemetry(
        nodeId: 'node-test',
      );

      expect(telemetry.nodeId, 'node-test');
      expect(telemetry.torchActive, isFalse);
      expect(telemetry.lastNotice, 'No active video track');
    });
  });
}
