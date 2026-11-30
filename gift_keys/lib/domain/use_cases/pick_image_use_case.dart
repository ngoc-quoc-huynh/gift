import 'package:file/file.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';

class const PickImageUseCase(final ImageRepository _imageRepository) {
  /// Returns the picked image scaled down so its shorter side is [minSide], or
  /// `null` if none was picked. A new image deletes the earlier pick
  /// [replacing].
  Future<File?> call({required int minSide, File? replacing}) async {
    final image = await _imageRepository.pickImageFromGallery();
    if (image == null) {
      return null;
    }

    try {
      final compressed = await _imageRepository.compressImage(
        image.path,
        minSide: minSide,
      );
      if (replacing != null) {
        await _imageRepository.deleteCompressedImage(replacing.path);
      }

      return compressed;
    } finally {
      // The picker leaves a full-size copy in the cache.
      await _imageRepository.deleteTempImage(image.path);
    }
  }
}
