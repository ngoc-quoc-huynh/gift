import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';

final class DeleteKeyUseCase {
  const DeleteKeyUseCase(this._keyRepository, this._imageRepository);

  final KeyRepository _keyRepository;
  final ImageRepository _imageRepository;

  Future<void> call(int id) async {
    // Delete the key first, so a failure never leaves a key without its image.
    await _keyRepository.deleteKey(id);
    await _imageRepository.deleteImage(id);
  }
}
