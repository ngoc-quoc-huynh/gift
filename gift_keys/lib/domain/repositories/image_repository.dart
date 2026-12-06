import 'package:file/file.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';

abstract interface class ImageRepository {
  /// Returns the picked image, or `null` if the user picked none.
  ///
  /// The file is a temporary full-size copy; delete it with [deleteTempImage].
  /// Throws [ImagePickException] if picking fails.
  Future<File?> pickImageFromGallery();

  /// Returns the image at [path] scaled down so its shorter side is [minSide].
  /// A smaller image keeps its size. Deletes the images compressed before.
  ///
  /// Throws [ImagePickException] if compressing fails or produces no image.
  Future<File> compressImage(String path, {required int minSide});

  /// Deletes the temporary image at [path]. Failures are logged, not thrown,
  /// since a leftover file only costs cache space.
  Future<void> deleteTempImage(String path);

  /// Moves the image at [sourcePath] to the file of [id]. Does nothing if it is
  /// already there.
  ///
  /// Throws [ImageStorageException] if moving fails.
  Future<void> saveImage(String sourcePath, {required int id});

  /// Returns the file for the image of [id], which may not exist.
  File imageFile(int id);

  /// Throws [ImageStorageException] if deleting fails.
  Future<void> deleteAllImages();

  /// Deletes the image of [id], if there is one.
  ///
  /// Throws [ImageStorageException] if deleting fails.
  Future<void> deleteImage(int id);

  /// Deletes all temporary files, including images not saved yet.
  ///
  /// Throws [ImageStorageException] if deleting fails.
  Future<void> clearCache();
}
