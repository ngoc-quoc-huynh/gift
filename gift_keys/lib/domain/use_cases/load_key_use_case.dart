import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';

class const LoadKeyUseCase(final KeyRepository _keyRepository) {
  Future<GiftKey> call(int id) => _keyRepository.loadKey(id);
}
