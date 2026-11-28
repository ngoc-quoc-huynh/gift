import 'package:file/memory.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/infrastructure/repositories/file_image_repository.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart';

import '../../mocks.dart';

void main() {
  final fileSystem = MemoryFileSystem();
  final imagePicker = MockImagePicker();
  final loggerRepository = MockLoggerRepository();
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
        () => loggerRepository.logException(
          any(),
          exception: any(named: 'exception'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ]);
      for (final verification in verifications) {
        verification.called(1);
      }
    });
  });

  group('compressImage', () {
    // TODO: Check how to mock FlutterImageCompress.compressAndGetFile.
  });

  group('saveImage', () {
    test('completes correctly when the paths are different.', () async {
      final file = fileSystem.file(join(tmpDir.path, '/test.webp'))
        ..createSync(recursive: true);
      addTearDown(() => appDir.delete(recursive: true));

      await expectLater(repository.saveImage(file.path, id: 1), completes);
      verify(() => loggerRepository.logInfo(any())).called(1);
    });

    test('completes correctly when the paths are equal.', () async {
      final file = fileSystem.file(join(imagesDir.path, '1.webp'))
        ..createSync(recursive: true);

      await expectLater(repository.saveImage(file.path, id: 1), completes);
      verify(() => loggerRepository.logWarning(any())).called(1);
    });

    test('throws ImageStorageException if source does not exist.', () async {
      addTearDown(() => imagesDir.deleteSync(recursive: true));
      await expectLater(
        repository.saveImage('missing.webp', id: 2),
        throwsA(const ImageStorageException()),
      );
      verify(
        () => loggerRepository.logException(
          any(),
          exception: any(named: 'exception'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    });

    test('never leaves an empty target file.', () async {
      addTearDown(() => imagesDir.deleteSync(recursive: true));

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
      addTearDown(() => imagesDir.delete(recursive: true));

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
  });
}
