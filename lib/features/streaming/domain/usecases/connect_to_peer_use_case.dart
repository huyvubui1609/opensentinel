import 'package:injectable/injectable.dart';
import '../repositories/streaming_repository.dart';

@injectable
class ConnectToPeerUseCase {
  final IWebRtcRepository _repository;

  ConnectToPeerUseCase(this._repository);

  Future<void> call({required String signalingUrl}) {
    return _repository.connectToPeer(signalingUrl: signalingUrl);
  }
}
