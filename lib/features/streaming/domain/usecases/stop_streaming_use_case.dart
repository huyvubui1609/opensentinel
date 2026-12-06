import 'package:injectable/injectable.dart';
import '../repositories/streaming_repository.dart';

@injectable
class StopStreamingUseCase {
  final IWebRtcRepository _repository;

  StopStreamingUseCase(this._repository);

  Future<void> call() {
    return _repository.stopStream();
  }
}
