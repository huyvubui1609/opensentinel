// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../../features/app_role/presentation/cubit/app_role_cubit.dart'
    as _i898;
import '../../features/discovery/data/datasources/ble_scanner_data_source.dart'
    as _i297;
import '../../features/discovery/data/repositories/nsd_discovery_repository_impl.dart'
    as _i585;
import '../../features/discovery/domain/repositories/discovery_repository.dart'
    as _i949;
import '../../features/discovery/domain/services/ble_proximity_service.dart'
    as _i776;
import '../../features/discovery/domain/usecases/advertise_service_use_case.dart'
    as _i868;
import '../../features/discovery/domain/usecases/scan_network_nodes_use_case.dart'
    as _i129;
import '../../features/discovery/presentation/bloc/discovery_bloc.dart'
    as _i937;
import '../../features/local_storage/data/datasources/app_database.dart'
    as _i616;
import '../../features/local_storage/data/datasources/evidence_recording_service.dart'
    as _i725;
import '../../features/local_storage/data/repositories/drift_evidence_repository_impl.dart'
    as _i518;
import '../../features/local_storage/domain/repositories/evidence_repository.dart'
    as _i733;
import '../../features/streaming/data/datasources/local_signaling_server.dart'
    as _i489;
import '../../features/streaming/data/datasources/signaling_client.dart'
    as _i273;
import '../../features/streaming/data/datasources/webrtc_media_data_source.dart'
    as _i193;
import '../../features/streaming/data/datasources/webrtc_stats_isolate_engine.dart'
    as _i165;
import '../../features/streaming/data/repositories/webrtc_repository_impl.dart'
    as _i232;
import '../../features/streaming/domain/repositories/streaming_repository.dart'
    as _i631;
import '../../features/streaming/domain/usecases/connect_to_peer_use_case.dart'
    as _i623;
import '../../features/streaming/domain/usecases/start_broadcasting_use_case.dart'
    as _i78;
import '../../features/streaming/domain/usecases/stop_streaming_use_case.dart'
    as _i851;
import '../../features/streaming/presentation/bloc/streaming_bloc.dart'
    as _i279;
import '../../features/telemetry/data/datasources/data_channel_manager.dart'
    as _i872;
import '../../features/telemetry/data/datasources/edge_node_telemetry_service.dart'
    as _i140;
import '../../features/telemetry/data/datasources/hardware_actuator_data_source.dart'
    as _i5;
import '../../features/telemetry/data/repositories/telemetry_repository_impl.dart'
    as _i841;
import '../../features/telemetry/domain/repositories/telemetry_repository.dart'
    as _i870;
import '../../features/telemetry/domain/usecases/broadcast_telemetry_use_case.dart'
    as _i962;
import '../../features/telemetry/domain/usecases/listen_actuator_commands_use_case.dart'
    as _i234;
import '../../features/telemetry/domain/usecases/listen_telemetry_use_case.dart'
    as _i737;
import '../../features/telemetry/domain/usecases/send_actuator_command_use_case.dart'
    as _i848;
import '../network/network_info.dart' as _i932;
import '../platform/platform_detector.dart' as _i680;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.factory<_i273.SignalingClient>(() => _i273.SignalingClient());
    gh.factory<_i165.WebRtcStatsIsolateEngine>(
      () => _i165.WebRtcStatsIsolateEngine(),
    );
    gh.lazySingleton<_i297.BleScannerDataSource>(
      () => _i297.BleScannerDataSource(),
    );
    gh.lazySingleton<_i616.AppDatabase>(() => _i616.AppDatabase());
    gh.lazySingleton<_i489.LocalSignalingServer>(
      () => _i489.LocalSignalingServer(),
    );
    gh.lazySingleton<_i193.WebRtcMediaDataSource>(
      () => _i193.WebRtcMediaDataSource(),
    );
    gh.lazySingleton<_i872.DataChannelManager>(
      () => _i872.DataChannelManager(),
    );
    gh.lazySingleton<_i680.PlatformDetector>(
      () => const _i680.PlatformDetectorImpl(),
    );
    gh.lazySingleton<_i932.NetworkInfo>(() => _i932.NetworkInfoImpl());
    gh.lazySingleton<_i949.IDiscoveryRepository>(
      () => _i585.NsdDiscoveryRepositoryImpl(),
    );
    gh.lazySingleton<_i5.HardwareActuatorDataSource>(
      () => _i5.HardwareActuatorDataSource(gh<_i193.WebRtcMediaDataSource>()),
    );
    gh.factory<_i898.AppRoleCubit>(
      () => _i898.AppRoleCubit(gh<_i680.PlatformDetector>()),
    );
    gh.lazySingleton<_i868.AdvertiseServiceUseCase>(
      () => _i868.AdvertiseServiceUseCase(gh<_i949.IDiscoveryRepository>()),
    );
    gh.lazySingleton<_i129.ScanNetworkNodesUseCase>(
      () => _i129.ScanNetworkNodesUseCase(gh<_i949.IDiscoveryRepository>()),
    );
    gh.lazySingleton<_i870.ITelemetryRepository>(
      () => _i841.TelemetryRepositoryImpl(gh<_i872.DataChannelManager>()),
    );
    gh.lazySingleton<_i733.IStorageRepository>(
      () => _i518.DriftEvidenceRepositoryImpl(gh<_i616.AppDatabase>()),
    );
    gh.lazySingleton<_i631.IWebRtcRepository>(
      () => _i232.WebRtcRepositoryImpl(
        mediaDataSource: gh<_i193.WebRtcMediaDataSource>(),
        signalingServer: gh<_i489.LocalSignalingServer>(),
        signalingClient: gh<_i273.SignalingClient>(),
        statsEngine: gh<_i165.WebRtcStatsIsolateEngine>(),
        dataChannelManager: gh<_i872.DataChannelManager>(),
      ),
    );
    gh.factory<_i937.DiscoveryBloc>(
      () => _i937.DiscoveryBloc(gh<_i129.ScanNetworkNodesUseCase>()),
    );
    gh.lazySingleton<_i962.BroadcastTelemetryUseCase>(
      () => _i962.BroadcastTelemetryUseCase(gh<_i870.ITelemetryRepository>()),
    );
    gh.lazySingleton<_i234.ListenActuatorCommandsUseCase>(
      () =>
          _i234.ListenActuatorCommandsUseCase(gh<_i870.ITelemetryRepository>()),
    );
    gh.lazySingleton<_i737.ListenTelemetryUseCase>(
      () => _i737.ListenTelemetryUseCase(gh<_i870.ITelemetryRepository>()),
    );
    gh.lazySingleton<_i848.SendActuatorCommandUseCase>(
      () => _i848.SendActuatorCommandUseCase(gh<_i870.ITelemetryRepository>()),
    );
    gh.lazySingleton<_i140.EdgeNodeTelemetryService>(
      () => _i140.EdgeNodeTelemetryService(
        gh<_i5.HardwareActuatorDataSource>(),
        gh<_i870.ITelemetryRepository>(),
      ),
    );
    gh.lazySingleton<_i776.BleProximityService>(
      () => _i776.BleProximityService(
        gh<_i297.BleScannerDataSource>(),
        gh<_i733.IStorageRepository>(),
      ),
    );
    gh.factory<_i623.ConnectToPeerUseCase>(
      () => _i623.ConnectToPeerUseCase(gh<_i631.IWebRtcRepository>()),
    );
    gh.factory<_i78.StartBroadcastingUseCase>(
      () => _i78.StartBroadcastingUseCase(gh<_i631.IWebRtcRepository>()),
    );
    gh.factory<_i851.StopStreamingUseCase>(
      () => _i851.StopStreamingUseCase(gh<_i631.IWebRtcRepository>()),
    );
    gh.factory<_i279.StreamingBloc>(
      () => _i279.StreamingBloc(
        repository: gh<_i631.IWebRtcRepository>(),
        startBroadcastingUseCase: gh<_i78.StartBroadcastingUseCase>(),
        connectToPeerUseCase: gh<_i623.ConnectToPeerUseCase>(),
        stopStreamingUseCase: gh<_i851.StopStreamingUseCase>(),
        networkInfo: gh<_i932.NetworkInfo>(),
        advertiseUseCase: gh<_i868.AdvertiseServiceUseCase>(),
        edgeTelemetryService: gh<_i140.EdgeNodeTelemetryService>(),
      ),
    );
    gh.lazySingleton<_i725.EvidenceRecordingService>(
      () => _i725.EvidenceRecordingService(gh<_i733.IStorageRepository>()),
    );
    return this;
  }
}
