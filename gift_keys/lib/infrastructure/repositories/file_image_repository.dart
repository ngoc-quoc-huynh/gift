import 'package:file/file.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';

final class FileImageRepository({
  required final ImagePicker _imagePicker,
  required final FileSystem _fileSystem,
  required Directory appDir,
  required final Directory _tmpDir,
  required final LoggerRepository _loggerRepository,
}) implements ImageRepository {
  final Directory _imagesDir = _fileSystem.directory(
    join(appDir.path, 'images'),
  );

  @override
  Future<File?> pickImageFromGallery() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: .gallery,
      );
      final result = switch (pickedFile) {
        null => null,
        XFile(:final path) => _fileSystem.file(path),
      };
      _loggerRepository.logInfo('Picked image from gallery: ${result?.path}');

      return result;
    } on PlatformException catch (e, stackTrace) {
      _fail(
        'Could not pick image from gallery.',
        e,
        stackTrace,
        exception: const ImagePickException(),
      );
    }
  }

  @override
  Future<File?> compressImage(String path, {required int minWidth}) async {
    try {
      final compressedImage = await FlutterImageCompress.compressAndGetFile(
        path,
        join(_tmpDir.path, 'compressed.webp'),
        format: .webp,
        minWidth: minWidth,
        quality: 85,
      );
      final result = switch (compressedImage) {
        null => null,
        XFile(:final path) => _fileSystem.file(path),
      };
      _loggerRepository.logInfo('Compressed image: ${result?.path}');

      return result;
    } on PlatformException catch (e, stackTrace) {
      _fail(
        'Could not compress image.',
        e,
        stackTrace,
        exception: const ImagePickException(),
      );
    }
  }

  @override
  Future<void> saveImage(String sourcePath, {required int id}) async {
    try {
      final file = imageFile(id);
      // Only create the directory, so readers never see an empty image.
      _imagesDir.createSync(recursive: true);

      if (file.path != sourcePath) {
        await _fileSystem.file(sourcePath).rename(file.path);
        _loggerRepository.logInfo('Moved file to app dir: ${file.path}');
      } else {
        _loggerRepository.logWarning(
          'Source path $sourcePath does already exist in app directory, '
          'skipping movement.',
        );
      }
    } on FileSystemException catch (e, stackTrace) {
      _fail('Failed to move image: $id', e, stackTrace);
    }
  }

  @override
  File imageFile(int id) => _fileSystem.file(join(_imagesDir.path, '$id.webp'));

  @override
  Future<void> deleteAllImages() async {
    try {
      if (_imagesDir.existsSync()) {
        await _imagesDir.delete(recursive: true);

        _loggerRepository.logInfo('Deleted all images.');
      } else {
        _loggerRepository.logWarning(
          'No image directory found, skipping deletion.',
        );
      }
    } on FileSystemException catch (e, stackTrace) {
      _fail('Failed to delete all images.', e, stackTrace);
    }
  }

  @override
  Future<void> deleteImage(int id) async {
    try {
      final file = imageFile(id);

      if (file.existsSync()) {
        await file.delete();
        _loggerRepository.logInfo('Deleting image: ${file.path}');
      } else {
        _loggerRepository.logWarning(
          'Image: ${file.path} not found, skipping deletion.',
        );
      }
    } on FileSystemException catch (e, stackTrace) {
      _fail('Failed to delete image: $id', e, stackTrace);
    }
  }

  @override
  Future<void> clearCache() async {
    if (_tmpDir.existsSync()) {
      await _tmpDir.delete(recursive: true);
      _loggerRepository.logInfo('Clearing cache.');
    } else {
      _loggerRepository.logWarning(
        'Temporary directory not found, skipping deletion.',
      );
    }
  }

  Never _fail(
    String message,
    Exception e,
    StackTrace stackTrace, {
    AppException exception = const ImageStorageException(),
  }) {
    _loggerRepository.logException(
      message,
      exception: e,
      stackTrace: stackTrace,
    );
    Error.throwWithStackTrace(exception, stackTrace);
  }
}
