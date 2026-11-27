import 'package:file/file.dart';

abstract interface class ImageRepository {
  const ImageRepository();

  Future<File?> pickImageFromGallery();

  Future<File?> compressImage(String path, int minWidth);

  Future<void> moveImageToAppDir(String sourcePath, int id);

  File loadImage(int id);

  Future<void> deleteAllImages();

  Future<void> deleteImage(int id);

  Future<void> clearCache();
}
