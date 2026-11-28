import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';

class const ResetKeysUseCase(
  final KeyRepository _keyRepository,
  final ImageRepository _imageRepository,
) {
  Future<void> call() async {
    // Delete the keys first, so a failure never leaves keys without images.
    await _keyRepository.deleteAllKeys();
    try {
      await _imageRepository.deleteAllImages();
    } on ImageStorageException {
      // The keys are gone, so the reset is done. Ids are never reused.
    }
  }
}
