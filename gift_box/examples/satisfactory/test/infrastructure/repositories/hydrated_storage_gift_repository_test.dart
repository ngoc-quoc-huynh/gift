import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/gift_exception.dart';
import 'package:gift_box_satisfactory/infrastructure/repositories/hydrated_storage_gift_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  const key = 'hydrated_value.has_opened_gift';
  final storage = MockStorage();
  final logger = MockLoggerRepository();
  final repository = HydratedStorageGiftRepository(storage, logger);

  When<dynamic> whenRead() => when(() => storage.read(key));

  When<Future<void>> whenWrite() => when(
    // ignore: avoid-dynamic, since it is the method signature.
    () => storage.write(any(), any<dynamic>()),
  );

  tearDown(() {
    reset(storage);
    reset(logger);
  });

  test('isOpened is false when nothing is saved.', () {
    whenRead().thenReturn(null);

    expect(repository.isOpened(), completion(isFalse));
  });

  test('isOpened reads the value saved by the former cubit.', () {
    whenRead().thenReturn(<dynamic, dynamic>{'has_opened_gift': true});

    expect(repository.isOpened(), completion(isTrue));
  });

  test('markOpened writes the shape of the former cubit.', () async {
    whenWrite().thenAnswer((_) => Future<void>.value());

    await repository.markOpened();

    verify(() => storage.write(key, {'has_opened_gift': true})).called(1);
  });

  test('markOpened throws GiftStorageException when writing fails.', () {
    whenWrite().thenThrow(const FileSystemException());

    expect(repository.markOpened(), throwsA(isA<GiftStorageException>()));
  });
}
