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
    registerFallbackValue(PlatformException(code: 'code'));
    registerFallbackValue(StackTrace.empty);
    registerFallbackValue(CompressFormat.webp);
    FlutterImageCompressPlatform.instance = compressPlatform;
  });

  tearDown(() {
    clearInteractions(loggerRepository);
    clearInteractions(compressPlatform);
    // Each test starts with empty directories.
    for (final directory in [appDir, tmpDir]) {
      if (directory.existsSync()) directory.deleteSync(recursive: true);
    }
  });

  group('pickImageFromGallery', () {
    test('returns correctly when file is picked.', () async {
      final file = XFile(join(tmpDir.path, 'test.jpg'));
      when(
        () => imagePicker.pickImage(source: .gallery),
      ).thenAnswer((_) async => file);
      final result = await repository.pickImageFromGallery();

      expect(result, isNotNull);
      expect(result!.path, file.path);

      final verifications = verifyInOrder([
        () => imagePicker.pickImage(source: .gallery),
        () => loggerRepository.logInfo(any()),
      ]);
      for (final verification in verifications) {
        verification.called(1);
      }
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

    test('returns correctly when no file is picked.', () async {
      when(
        () => imagePicker.pickImage(source: .gallery),
      ).thenAnswer((_) async => null);

      final result = await repository.pickImageFromGallery();

      expect(result, isNull);

      final verifications = verifyInOrder([
        () => imagePicker.pickImage(source: .gallery),
        () => loggerRepository.logInfo(any()),
      ]);
      for (final verification in verifications) {
        verification.called(1);
      }
    });

    test('throws ImagePickException if picking fails.', () async {
      when(
        () => imagePicker.pickImage(source: .gallery),
      ).thenThrow(PlatformException(code: 'code'));

      await expectLater(
        repository.pickImageFromGallery(),
        throwsA(const ImagePickException()),
      );

      final verifications = verifyInOrder([
        () => imagePicker.pickImage(source: .gallery),
        () => loggerRepository.logError(
          any(),
          error: any(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ]);
      for (final verification in verifications) {
        verification.called(1);
      }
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

    test('returns the compressed file.', () async {
      when(compress).thenAnswer((_) async => XFile(targetPath));

      final result = await withClock(
        .fixed(now),
        () => repository.compressImage('picked.jpg', minSide: 800),
      );

      expect(result.path, targetPath);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('throws ImagePickException if no image is produced.', () async {
      when(compress).thenAnswer((_) async => null);

      await expectLater(
        withClock(
          .fixed(now),
          () => repository.compressImage('picked.jpg', minSide: 800),
        ),
        throwsA(const ImagePickException()),
      );
      verify(() => loggerRepository.logWarning(any())).called(1);
    });

    test('throws ImagePickException if compressing fails.', () async {
      when(compress).thenThrow(CompressError('failed', code: 'decode_failed'));

      await expectLater(
        withClock(
          .fixed(now),
          () => repository.compressImage('picked.jpg', minSide: 800),
        ),
        throwsA(const ImagePickException()),
      );
      verify(
        () => loggerRepository.logError(
          any(),
          error: any(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    });

    test(
      'throws ImagePickException if the directory cannot be created.',
      () async {
        fileSystem
            .file(join(tmpDir.path, 'compressed'))
            .createSync(recursive: true);

        await expectLater(
          repository.compressImage('picked.jpg', minSide: 800),
          throwsA(const ImagePickException()),
        );
        verifyNever(compress);
      },
    );

    test('keeps the picked path out of the error log.', () async {
      when(compress).thenThrow(
        CompressError('Image file does not exist in picked.jpg.'),
      );

      await expectLater(
        withClock(
          .fixed(now),
          () => repository.compressImage('picked.jpg', minSide: 800),
        ),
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

  group('compressImage paths', () {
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

    test('ignores a missing file.', () async {
      await expectLater(
        repository.deleteTempImage(join(tmpDir.path, 'missing.jpg')),
        completes,
      );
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

      await expectLater(repository.saveImage(file.path, id: 1), completes);
      expect(file.existsSync(), isFalse);
      expect(repository.imageFile(1).existsSync(), isTrue);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('completes correctly when the paths are equal.', () async {
      final file = fileSystem.file(join(imagesDir.path, '1.webp'))
        ..createSync(recursive: true);

      await expectLater(repository.saveImage(file.path, id: 1), completes);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('throws ImageStorageException if source does not exist.', () async {
      await expectLater(
        repository.saveImage('missing.webp', id: 2),
        throwsA(const ImageStorageException()),
      );
      verify(
        () => loggerRepository.logError(
          any(),
          error: any(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    });

    test('never leaves an empty target file.', () async {
      await expectLater(
        repository.saveImage('missing.webp', id: 4),
        throwsA(const ImageStorageException()),
      );
      expect(repository.imageFile(4).existsSync(), isFalse);
    });
  });

  group('imageFile', () {
    test('returns correctly', () {
      expect(repository.imageFile(1).path, join(imagesDir.path, '1.webp'));
      verifyNever(() => loggerRepository.logInfo(any()));
    });
  });

  group('deleteAllImages', () {
    test('returns correctly when directory exists.', () async {
      imagesDir.createSync(recursive: true);
      await expectLater(repository.deleteAllImages(), completes);

      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('returns correctly when directory does not exist.', () async {
      await expectLater(repository.deleteAllImages(), completes);

      verify(() => loggerRepository.logWarning(any())).called(1);
    });
  });

  group('deleteImage', () {
    test('returns correctly when file exists.', () async {
      fileSystem
          .file(join(imagesDir.path, '1.webp'))
          .createSync(recursive: true);

      await expectLater(repository.deleteImage(1), completes);

      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('returns correctly when file does not exist.', () async {
      await expectLater(repository.deleteImage(1), completes);

      verify(() => loggerRepository.logWarning(any())).called(1);
    });
  });

  group('clearCache', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    test('returns correctly when tmp directory exists.', () async {
      tmpDir.createSync();
      await expectLater(repository.clearCache(), completes);

      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('returns correctly when tmp does not directory exist.', () async {
      await expectLater(repository.clearCache(), completes);

      verify(() => loggerRepository.logWarning(any())).called(1);
    });

    test('throws ImageStorageException if deletion fails.', () async {
      final failingTmpDir = MockDirectory();
      when(failingTmpDir.existsSync).thenReturn(true);
      when(
        () => failingTmpDir.delete(recursive: true),
      ).thenThrow(const FileSystemException('failed'));
      final failingRepository = FileImageRepository(
        imagePicker: imagePicker,
        fileSystem: fileSystem,
        appDir: appDir,
        tmpDir: failingTmpDir,
        loggerRepository: loggerRepository,
      );

      await expectLater(
        failingRepository.clearCache(),
        throwsA(const ImageStorageException()),
      );
      verify(
        () => loggerRepository.logError(
          any(),
          error: any(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    });
  });
}
