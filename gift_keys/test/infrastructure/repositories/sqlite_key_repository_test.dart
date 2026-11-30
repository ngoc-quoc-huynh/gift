import 'dart:async';
import 'dart:io' as io;

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/infrastructure/repositories/sqlite_key_repository.dart';
import 'package:path/path.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlite_async/sqlite_async.dart';

import '../../mocks.dart';

void main() {
  late io.Directory tmpDir;
  late SqliteKeyRepository repository;

  setUpAll(() async {
    tmpDir = io.Directory.systemTemp.createTempSync('gift_keys_test');
    repository = await SqliteKeyRepository(
      SqliteDatabase(path: join(tmpDir.path, 'app.db')),
      MockLoggerRepository(),
    ).initialize();
  });

  tearDownAll(() => tmpDir.deleteSync(recursive: true));

  test('deleteAllKeys removes all keys.', () async {
    await repository.saveKey(
      name: 'name',
      birthday: .utc(2025),
      aid: 'F000000001',
      password: '1234',
    );

    await repository.deleteAllKeys();

    expect(await repository.watchKeyMetas().first, isEmpty);
  });

  test(
    'loadKey throws KeyNotFoundException if key does not exist.',
    () => expect(
      () => repository.loadKey(404),
      throwsA(const KeyNotFoundException()),
    ),
  );

  test('loadKey returns the saved birthday unchanged.', () async {
    addTearDown(repository.deleteAllKeys);
    final meta = await repository.saveKey(
      name: 'name',
      birthday: DateTime(2000, 2, 29),
      aid: 'F000000001',
      password: '1234',
    );

    expect((await repository.loadKey(meta.id)).birthday, DateTime(2000, 2, 29));
  });

  test(
    'updateKey throws KeyNotFoundException if key does not exist.',
    () => expect(
      () => repository.updateKey(
        GiftKey(
          id: 404,
          name: 'name',
          birthday: .utc(2025),
          aid: 'F000000001',
          password: '1234',
        ),
      ),
      throwsA(const KeyNotFoundException()),
    ),
  );

  test('updateKey stores every field and returns the new meta.', () async {
    addTearDown(repository.deleteAllKeys);
    final saved = await repository.saveKey(
      name: 'name',
      birthday: DateTime(2000),
      aid: 'F000000001',
      password: '1234',
    );
    final updated = GiftKey(
      id: saved.id,
      name: 'new name',
      birthday: DateTime(2001, 2, 3),
      aid: 'F000000002',
      password: '5678',
    );

    final meta = await repository.updateKey(updated);

    expect(
      meta,
      GiftKeyMeta(
        id: saved.id,
        name: 'new name',
        birthday: DateTime(2001, 2, 3),
      ),
    );
    expect(await repository.loadKey(saved.id), updated);
  });

  test('watchKeyMetas emits again after a key is updated.', () async {
    addTearDown(repository.deleteAllKeys);
    final saved = await repository.saveKey(
      name: 'name',
      birthday: .utc(2025),
      aid: 'F000000001',
      password: '1234',
    );
    final metas = StreamIterator(repository.watchKeyMetas());
    addTearDown(metas.cancel);
    expect(await metas.moveNext(), isTrue);

    await repository.updateKey(
      GiftKey(
        id: saved.id,
        name: 'new name',
        birthday: DateTime(2025),
        aid: 'F000000001',
        password: '1234',
      ),
    );

    expect(await metas.moveNext(), isTrue);
    expect(metas.current, [
      isA<GiftKeyMeta>().having((m) => m.name, 'name', 'new name'),
    ]);
  });

  test('updateKey throws KeyStorageException if the database fails.', () async {
    // Without migrations the table is missing.
    final broken = SqliteKeyRepository(
      SqliteDatabase(path: join(tmpDir.path, 'broken_update.db')),
      MockLoggerRepository(),
    );

    await expectLater(
      broken.updateKey(
        GiftKey(
          id: 1,
          name: 'name',
          birthday: .utc(2025),
          aid: 'F000000001',
          password: '1234',
        ),
      ),
      throwsA(const KeyStorageException()),
    );
  });

  test('watchKeyMetas emits again after a key is saved.', () async {
    final metas = StreamIterator(repository.watchKeyMetas());
    addTearDown(metas.cancel);

    expect(await metas.moveNext(), isTrue);
    expect(metas.current, isEmpty);

    await repository.saveKey(
      name: 'name',
      birthday: .utc(2025),
      aid: 'F000000001',
      password: '1234',
    );

    expect(await metas.moveNext(), isTrue);
    expect(metas.current, [
      isA<GiftKeyMeta>().having((m) => m.name, 'name', 'name'),
    ]);
    await repository.deleteAllKeys();
  });

  test('watchKeyMetas emits an empty list after deleteAllKeys.', () async {
    await repository.saveKey(
      name: 'name',
      birthday: .utc(2025),
      aid: 'F000000001',
      password: '1234',
    );
    final metas = StreamIterator(repository.watchKeyMetas());
    addTearDown(metas.cancel);

    expect(await metas.moveNext(), isTrue);
    expect(metas.current, hasLength(1));

    await repository.deleteAllKeys();

    expect(await metas.moveNext(), isTrue);
    expect(metas.current, isEmpty);
  });

  test('saveKey throws KeyStorageException if the database fails.', () async {
    // Without migrations the table is missing.
    final broken = SqliteKeyRepository(
      SqliteDatabase(path: join(tmpDir.path, 'broken.db')),
      MockLoggerRepository(),
    );

    await expectLater(
      broken.saveKey(
        name: 'name',
        birthday: .utc(2025),
        aid: 'F000000001',
        password: '1234',
      ),
      throwsA(const KeyStorageException()),
    );
  });

  test(
    'withoutParameters drops statement parameters from SqliteException.',
    () {
      final exception = SqliteException(
        extendedResultCode: 1,
        message: 'error',
        causingStatement: 'INSERT INTO key VALUES (?)',
        parametersToStatement: ['secret'],
      );

      final result = SqliteKeyRepository.withoutParameters(exception);

      expect(result.toString(), isNot(contains('secret')));
      expect(result.toString(), contains('error'));
      expect(result.toString(), contains('INSERT INTO key VALUES (?)'));
    },
  );
}
