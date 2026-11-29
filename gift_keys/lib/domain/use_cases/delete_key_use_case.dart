import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';

class const DeleteKeyUseCase(
  final KeyRepository _keyRepository,
  final ImageRepository _imageRepository,
) {
  Future<void> call(int id) async {
    // Delete the key first, so a failure never leaves a key without its image.
    await _keyRepository.deleteKey(id);
    try {
      await _imageRepository.deleteImage(id);
    } on ImageStorageException {
      // The key is gone, so the delete is done. Ids are never reused.
    }
  }
}
