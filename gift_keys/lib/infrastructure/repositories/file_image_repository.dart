import 'package:clock/clock.dart';
import 'package:file/file.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';

/// Stores key images as `images/<id>.webp` in `appDir`.
///
/// `tmpDir` must belong to the app: [clearCache] deletes all of it.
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
  late final Directory _compressedDir = _fileSystem.directory(
    join(_tmpDir.path, 'compressed'),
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
      // The path holds the original file name, which is user data.
      _loggerRepository.logInfo(
        result == null ? 'No image picked.' : 'Picked image from gallery.',
      );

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
  Future<File> compressImage(String path, {required int minSide}) async {
    try {
      await _compressedDir.create(recursive: true);
      final compressedImage = await FlutterImageCompress.compressAndGetFile(
        path,
        // A new file per pick gives each image its own image cache key.
        join(
          _compressedDir.path,
          '${clock.now().microsecondsSinceEpoch}.webp',
        ),
        format: .webp,
        minWidth: minSide,
        minHeight: minSide,
        quality: 85,
      );
      if (compressedImage == null) {
        _loggerRepository.logWarning('Compressing produced no image.');
        throw const ImagePickException();
      }
      await _deleteOtherCompressedImages(compressedImage.path);
      _loggerRepository.logInfo('Compressed image: ${compressedImage.path}');

      return _fileSystem.file(compressedImage.path);
      // The plugin reports native and input failures as CompressError, an
      // Error subclass, so they are runtime failures here, not bugs.
      // ignore: avoid_catching_errors
    } on CompressError catch (e, stackTrace) {
      _fail(
        'Could not compress image.',
        // Some messages contain the picked path, which holds user data.
        'CompressError(code: ${e.code})',
        stackTrace,
        exception: const ImagePickException(),
      );
    } on FileSystemException catch (e, stackTrace) {
      _fail(
        'Could not create the compressed image directory.',
        e,
        stackTrace,
        exception: const ImagePickException(),
      );
    }
  }

  @override
  Future<void> deleteTempImage(String path) async {
    try {
      await _fileSystem.file(path).delete();
    } on FileSystemException catch (e) {
      _loggerRepository.logWarning(
        'Could not delete temporary image: ${e.message}',
      );
    }
  }

  /// Only the latest pick can still be saved, so earlier picks go.
  Future<void> _deleteOtherCompressedImages(String keptPath) async {
    try {
      await for (final entity in _compressedDir.list()) {
        if (!equals(entity.path, keptPath)) await entity.delete();
      }
    } on FileSystemException catch (e) {
      _loggerRepository.logWarning(
        'Could not delete earlier compressed images: ${e.message}',
      );
    }
  }

  @override
  Future<void> saveImage(String sourcePath, {required int id}) async {
    try {
      final file = imageFile(id);
      // Create only the directory, not the target file, so a failed rename
      // never leaves an empty image.
      await _imagesDir.create(recursive: true);

      if (file.path != sourcePath) {
        await _fileSystem.file(sourcePath).rename(file.path);
        _loggerRepository.logInfo('Moved file to app dir: ${file.path}');
      } else {
        _loggerRepository.logInfo('Image $id unchanged, skipping move.');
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
        _loggerRepository.logInfo('Deleted image: ${file.path}');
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
    try {
      if (_tmpDir.existsSync()) {
        await _tmpDir.delete(recursive: true);
        _loggerRepository.logInfo('Cleared cache.');
      } else {
        _loggerRepository.logWarning(
          'Temporary directory not found, skipping deletion.',
        );
      }
    } on FileSystemException catch (e, stackTrace) {
      _fail('Failed to clear cache.', e, stackTrace);
    }
  }

  Never _fail(
    String message,
    Object e,
    StackTrace stackTrace, {
    AppException exception = const ImageStorageException(),
  }) {
    _loggerRepository.logError(
      message,
      error: e,
      stackTrace: stackTrace,
    );
    Error.throwWithStackTrace(exception, stackTrace);
  }
}
