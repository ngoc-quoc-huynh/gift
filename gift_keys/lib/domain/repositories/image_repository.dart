import 'package:file/file.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';

abstract interface class ImageRepository {
  /// Returns the picked image, or `null` if the user picked none.
  ///
  /// Throws [ImagePickException] if picking fails.
  Future<File?> pickImageFromGallery();

  /// Returns the image at [path] compressed to [minWidth], or `null` if none
  /// was produced.
  ///
  /// Throws [ImagePickException] if compressing fails.
  Future<File?> compressImage(String path, {required int minWidth});

  Future<void> saveImage(String sourcePath, {required int id});

  /// Returns the file for the image of [id], which may not exist.
  File imageFile(int id);

  Future<void> deleteAllImages();

  Future<void> deleteImage(int id);

  Future<void> clearCache();
}
