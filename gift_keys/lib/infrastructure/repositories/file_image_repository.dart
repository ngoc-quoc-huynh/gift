import 'package:file/file.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';

final class FileImageRepository implements ImageRepository {
  FileImageRepository({
    required ImagePicker imagePicker,
    required FileSystem fileSystem,
    required Directory appDir,
    required Directory tmpDir,
    required LoggerRepository loggerRepository,
  }) : _imagePicker = imagePicker,
       _fileSystem = fileSystem,
       _imagesDir = fileSystem.directory(join(appDir.path, 'images')),
       _tmpDir = tmpDir,
       _loggerRepository = loggerRepository;

  final ImagePicker _imagePicker;
  final FileSystem _fileSystem;
  final Directory _imagesDir;
  final Directory _tmpDir;
  final LoggerRepository _loggerRepository;

  @override
  Future<File?> pickImageFromGallery() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
      );
      final result = switch (pickedFile) {
        null => null,
        XFile(:final path) => _fileSystem.file(path),
      };
      _loggerRepository.logInfo('Picked image from gallery: ${result?.path}');

      return result;
    } on PlatformException catch (e, stackTrace) {
      _loggerRepository.logException(
        'Could not pick image from gallery.',
        exception: e,
        stackTrace: stackTrace,
      );

      return null;
    }
  }

  @override
  Future<File?> compressImage(String path, int minWidth) async {
    try {
      final compressedImage = await FlutterImageCompress.compressAndGetFile(
        path,
        join(_tmpDir.path, 'compressed.webp'),
        format: CompressFormat.webp,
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
      _loggerRepository.logException(
        'Could not compress image.',
        exception: e,
        stackTrace: stackTrace,
      );

      return null;
    }
  }

  @override
  Future<void> moveImageToAppDir(String sourcePath, int id) async {
    try {
      final file = loadImage(id);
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
  File loadImage(int id) => _fileSystem.file(join(_imagesDir.path, '$id.webp'));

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
      final file = loadImage(id);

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

  Never _fail(String message, Exception e, StackTrace stackTrace) {
    _loggerRepository.logException(
      message,
      exception: e,
      stackTrace: stackTrace,
    );
    Error.throwWithStackTrace(const ImageStorageException(), stackTrace);
  }
}
