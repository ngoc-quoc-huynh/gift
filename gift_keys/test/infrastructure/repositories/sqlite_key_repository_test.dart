import 'dart:async';
import 'dart:io' as io;

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/key_meta.dart';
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

  test('deleteKeys removes all keys.', () async {
    await repository.saveKey(
      name: 'name',
      birthday: DateTime.utc(2025),
      aid: 'F000000001',
      password: '1234',
    );

    await repository.deleteKeys();

    expect(await repository.watchKeyMetas().first, isEmpty);
  });

  test(
    'loadKey throws KeyNotFoundException if key does not exist.',
    () => expect(
      () => repository.loadKey(404),
      throwsA(const KeyNotFoundException()),
    ),
  );

  test('watchKeyMetas emits again after a key is saved.', () async {
    final metas = StreamIterator(repository.watchKeyMetas());
    addTearDown(metas.cancel);

    expect(await metas.moveNext(), isTrue);
    expect(metas.current, isEmpty);

    await repository.saveKey(
      name: 'name',
      birthday: DateTime.utc(2025),
      aid: 'F000000001',
      password: '1234',
    );

    expect(await metas.moveNext(), isTrue);
    expect(metas.current, [
      isA<GiftKeyMeta>().having((m) => m.name, 'name', 'name'),
    ]);
    await repository.deleteKeys();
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
    },
  );
}
