import 'package:injectable/injectable.dart';
import '../../../../core/constants/app_constants.dart';
import '../repositories/streaming_repository.dart';

@injectable
class StartBroadcastingUseCase {
  final IWebRtcRepository _repository;

  StartBroadcastingUseCase(this._repository);

  Future<void> call({int port = AppConstants.defaultSignalingPort}) {
    return _repository.startBroadcasting(port: port);
  }
}
