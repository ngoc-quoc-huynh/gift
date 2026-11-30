import 'package:clock/clock.dart';
import 'package:file/file.dart';
import 'package:file/memory.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/infrastructure/repositories/file_image_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart';

import '../../mocks.dart';

void main() {
  final fileSystem = MemoryFileSystem();
  final imagePicker = MockImagePicker();
  final loggerRepository = MockLoggerRepository();
  final compressPlatform = MockFlutterImageCompressPlatform();
  final appDir = fileSystem.directory('app');
  final tmpDir = fileSystem.directory('tmp');
  final imagesDir = fileSystem.directory(join(appDir.path, 'images'));
  final repository = FileImageRepository(
    imagePicker: imagePicker,
    fileSystem: fileSystem,
    appDir: appDir,
    tmpDir: tmpDir,
    loggerRepository: loggerRepository,
  );

  setUpAll(() {
    registerFallbackValue(CompressFormat.webp);
    FlutterImageCompressPlatform.instance = compressPlatform;
  });

  tearDown(() {
    reset(imagePicker);
    reset(loggerRepository);
    reset(compressPlatform);
    // Each test starts with empty directories.
    for (final directory in [appDir, tmpDir]) {
      if (directory.existsSync()) directory.deleteSync(recursive: true);
    }
  });

  /// A directory that exists but cannot be deleted.
  Directory undeletableDirectory() {
    final directory = MockDirectory();
    when(() => directory.path).thenReturn('undeletable');
    when(directory.existsSync).thenReturn(true);
    when(
      () => directory.delete(recursive: true),
    ).thenThrow(const FileSystemException('failed'));
    return directory;
  }

  void verifyErrorLogged() => verify(
    () => loggerRepository.logError(
      any(),
      error: any(named: 'error'),
      stackTrace: any(named: 'stackTrace'),
    ),
  ).called(1);

  group('pickImageFromGallery', () {
    test('returns the picked file.', () async {
      final file = XFile(join(tmpDir.path, 'test.jpg'));
      when(
        () => imagePicker.pickImage(source: .gallery),
      ).thenAnswer((_) async => file);

      final result = await repository.pickImageFromGallery();

      expect(result?.path, file.path);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('keeps the picked path out of the log.', () async {
      when(
        () => imagePicker.pickImage(source: .gallery),
      ).thenAnswer((_) async => XFile(join(tmpDir.path, 'Anna.jpg')));

      await repository.pickImageFromGallery();

      final message =
          verify(() => loggerRepository.logInfo(captureAny())).captured.single
              as String;
      expect(message, isNot(contains('Anna')));
    });

    test('returns null when no file is picked.', () async {
      when(
        () => imagePicker.pickImage(source: .gallery),
      ).thenAnswer((_) async => null);

      expect(await repository.pickImageFromGallery(), isNull);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('throws ImagePickException when picking fails.', () async {
      when(
        () => imagePicker.pickImage(source: .gallery),
      ).thenThrow(PlatformException(code: 'code'));

      await expectLater(
        repository.pickImageFromGallery(),
        throwsA(const ImagePickException()),
      );
      verifyErrorLogged();
    });
  });

  group('compressImage', () {
    final now = DateTime(2025);
    final targetPath = join(
      tmpDir.path,
      'compressed',
      '${now.microsecondsSinceEpoch}.webp',
    );
    Future<XFile?> compress() => compressPlatform.compressAndGetFile(
      'picked.jpg',
      targetPath,
      minWidth: 800,
      minHeight: 800,
      quality: 85,
      format: .webp,
    );
    Future<File> compressPicked() => withClock(
      .fixed(now),
      () => repository.compressImage('picked.jpg', minSide: 800),
    );

    test('returns the compressed file.', () async {
      when(compress).thenAnswer((_) async => XFile(targetPath));

      final result = await compressPicked();

      expect(result.path, targetPath);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('writes each pick to a new file.', () async {
      when(
        () => compressPlatform.compressAndGetFile(
          any(),
          any(),
          minWidth: any(named: 'minWidth'),
          minHeight: any(named: 'minHeight'),
          quality: any(named: 'quality'),
          format: any(named: 'format'),
        ),
      ).thenAnswer(
        (invocation) async =>
            XFile(invocation.positionalArguments[1] as String),
      );

      final first = await withClock(
        .fixed(DateTime(2025)),
        () => repository.compressImage('picked.jpg', minSide: 800),
      );
      final second = await withClock(
        .fixed(DateTime(2025, 1, 2)),
        () => repository.compressImage('picked.jpg', minSide: 800),
      );

      expect(first.path, isNot(second.path));
      expect(dirname(first.path), join(tmpDir.path, 'compressed'));
    });

    test('throws ImagePickException when no image is produced.', () async {
      when(compress).thenAnswer((_) async => null);

      await expectLater(
        compressPicked(),
        throwsA(const ImagePickException()),
      );
      verify(() => loggerRepository.logWarning(any())).called(1);
    });

    test('throws ImagePickException when compressing fails.', () async {
      when(compress).thenThrow(CompressError('failed', code: 'decode_failed'));

      await expectLater(
        compressPicked(),
        throwsA(const ImagePickException()),
      );
      verifyErrorLogged();
    });

    test(
      'throws ImagePickException when the directory cannot be created.',
      () async {
        fileSystem
            .file(join(tmpDir.path, 'compressed'))
            .createSync(recursive: true);

        await expectLater(
          compressPicked(),
          throwsA(const ImagePickException()),
        );
        verifyErrorLogged();
      },
    );

    test('keeps the picked path out of the error log.', () async {
      when(compress).thenThrow(
        CompressError('Image file does not exist in picked.jpg.'),
      );

      await expectLater(
        compressPicked(),
        throwsA(const ImagePickException()),
      );
      final error = verify(
        () => loggerRepository.logError(
          any(),
          error: captureAny(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).captured.single;
      expect(error.toString(), isNot(contains('picked.jpg')));
    });
  });

  group('deleteCompressedImage', () {
    final compressedDir = fileSystem.directory(join(tmpDir.path, 'compressed'));

    test('deletes only the given image.', () async {
      final deleted = compressedDir.childFile('1.webp')
        ..createSync(recursive: true);
      final other = compressedDir.childFile('2.webp')..createSync();

      await repository.deleteCompressedImage(deleted.path);

      expect(deleted.existsSync(), isFalse);
      expect(other.existsSync(), isTrue);
    });

    test('keeps an image outside the compressed directory.', () async {
      final saved = fileSystem.file(join(appDir.path, 'images', '1.webp'))
        ..createSync(recursive: true);

      await repository.deleteCompressedImage(saved.path);

      expect(saved.existsSync(), isTrue);
    });

    test('ignores a missing image.', () async {
      await expectLater(
        repository.deleteCompressedImage(
          compressedDir.childFile('missing.webp').path,
        ),
        completes,
      );
      verifyNever(() => loggerRepository.logWarning(any()));
    });

    test('logs a failed deletion without throwing.', () async {
      final directory = compressedDir.childDirectory('1.webp')
        ..createSync(recursive: true);
      directory.childFile('child').createSync();

      await expectLater(
        repository.deleteCompressedImage(directory.path),
        completes,
      );
      verify(() => loggerRepository.logWarning(any())).called(1);
    });
  });

  group('deleteTempImage', () {
    test('deletes the file.', () async {
      final file = fileSystem.file(join(tmpDir.path, 'picked.jpg'))
        ..createSync(recursive: true);

      await repository.deleteTempImage(file.path);

      expect(file.existsSync(), isFalse);
    });

    test('logs a failed deletion without throwing.', () async {
      final directory = fileSystem.directory(join(tmpDir.path, 'dir'))
        ..createSync(recursive: true);

      await expectLater(repository.deleteTempImage(directory.path), completes);
      verify(() => loggerRepository.logWarning(any())).called(1);
    });
  });

  group('saveImage', () {
    test('moves the image when the paths are different.', () async {
      final file = fileSystem.file(join(tmpDir.path, 'test.webp'))
        ..createSync(recursive: true);

      await repository.saveImage(file.path, id: 1);

      expect(file.existsSync(), isFalse);
      expect(repository.imageFile(1).existsSync(), isTrue);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('keeps the image when the paths are equal.', () async {
      final file = fileSystem.file(join(imagesDir.path, '1.webp'))
        ..createSync(recursive: true);

      await repository.saveImage(file.path, id: 1);

      expect(file.existsSync(), isTrue);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test(
      'throws ImageStorageException and leaves no target file when the '
      'source does not exist.',
      () async {
        await expectLater(
          repository.saveImage('missing.webp', id: 1),
          throwsA(const ImageStorageException()),
        );
        expect(repository.imageFile(1).existsSync(), isFalse);
        verifyErrorLogged();
      },
    );
  });

  group('imageFile', () {
    test('returns the webp file named after the id.', () {
      expect(repository.imageFile(1).path, join(imagesDir.path, '1.webp'));
    });
  });

  group('deleteAllImages', () {
    test('deletes the image directory.', () async {
      imagesDir.childFile('1.webp').createSync(recursive: true);

      await repository.deleteAllImages();

      expect(imagesDir.existsSync(), isFalse);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('logs a warning when the directory does not exist.', () async {
      await expectLater(repository.deleteAllImages(), completes);
      verify(() => loggerRepository.logWarning(any())).called(1);
    });

    test('throws ImageStorageException when deletion fails.', () async {
      final failingImagesDir = undeletableDirectory();
      final failingFileSystem = MockFileSystem();
      when(
        () => failingFileSystem.directory(any<String>()),
      ).thenReturn(failingImagesDir);
      final failingRepository = FileImageRepository(
        imagePicker: imagePicker,
        fileSystem: failingFileSystem,
        appDir: appDir,
        tmpDir: tmpDir,
        loggerRepository: loggerRepository,
      );

      await expectLater(
        failingRepository.deleteAllImages(),
        throwsA(const ImageStorageException()),
      );
      verifyErrorLogged();
    });
  });

  group('deleteImage', () {
    test('deletes the image file.', () async {
      final file = repository.imageFile(1)..createSync(recursive: true);

      await repository.deleteImage(1);

      expect(file.existsSync(), isFalse);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('logs a warning when the file does not exist.', () async {
      await expectLater(repository.deleteImage(1), completes);
      verify(() => loggerRepository.logWarning(any())).called(1);
    });

    test('throws ImageStorageException when deletion fails.', () async {
      final failingFile = MockFile();
      when(() => failingFile.path).thenReturn('1.webp');
      when(failingFile.existsSync).thenReturn(true);
      when(failingFile.delete).thenThrow(const FileSystemException('failed'));
      final failingFileSystem = MockFileSystem();
      when(
        () => failingFileSystem.directory(any<String>()),
      ).thenReturn(fileSystem.directory('images'));
      when(() => failingFileSystem.file(any<String>())).thenReturn(failingFile);
      final failingRepository = FileImageRepository(
        imagePicker: imagePicker,
        fileSystem: failingFileSystem,
        appDir: appDir,
        tmpDir: tmpDir,
        loggerRepository: loggerRepository,
      );

      await expectLater(
        failingRepository.deleteImage(1),
        throwsA(const ImageStorageException()),
      );
      verifyErrorLogged();
    });
  });

  group('clearCache', () {
    test('deletes the temporary directory.', () async {
      tmpDir.childFile('picked.jpg').createSync(recursive: true);

      await repository.clearCache();

      expect(tmpDir.existsSync(), isFalse);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('logs a warning when the directory does not exist.', () async {
      await expectLater(repository.clearCache(), completes);
      verify(() => loggerRepository.logWarning(any())).called(1);
    });

    test('throws ImageStorageException when deletion fails.', () async {
      final failingRepository = FileImageRepository(
        imagePicker: imagePicker,
        fileSystem: fileSystem,
        appDir: appDir,
        tmpDir: undeletableDirectory(),
        loggerRepository: loggerRepository,
      );

      await expectLater(
        failingRepository.clearCache(),
        throwsA(const ImageStorageException()),
      );
      verifyErrorLogged();
    });
  });
}
