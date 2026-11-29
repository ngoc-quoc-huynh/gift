import 'package:file/file.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';

class const PickImageUseCase(final ImageRepository _imageRepository) {
  /// Returns the picked image compressed to [minWidth], or `null` if none was
  /// picked.
  Future<File?> call({required int minWidth}) async {
    final image = await _imageRepository.pickImageFromGallery();
    if (image == null) {
      return null;
    }

    try {
      return await _imageRepository.compressImage(
        image.path,
        minWidth: minWidth,
      );
    } finally {
      // The picker leaves a full-size copy in the cache.
      await _imageRepository.deleteTempImage(image.path);
    }
  }
}
