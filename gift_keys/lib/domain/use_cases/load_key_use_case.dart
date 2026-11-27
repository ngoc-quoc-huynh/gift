import 'package:gift_keys/domain/models/key.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';

class LoadKeyUseCase {
  const LoadKeyUseCase(this._keyRepository);

  final KeyRepository _keyRepository;

  Future<GiftKey> call(int id) => _keyRepository.loadKey(id);
}
