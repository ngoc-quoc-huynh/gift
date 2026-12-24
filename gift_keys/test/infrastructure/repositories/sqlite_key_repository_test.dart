import 'dart:async';
import 'dart:io' as io;

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/models/gift_key_draft.dart';
import 'package:gift_keys/domain/models/gift_key_meta.dart';
import 'package:gift_keys/infrastructure/repositories/sqlite_key_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart';
import 'package:sqlite_async/sqlite_async.dart';

import '../../mocks.dart';

void main() {
  late io.Directory tmpDir;
  late SqliteDatabase appDb;
  late SqliteKeyRepository repository;

  setUpAll(() async {
    tmpDir = io.Directory.systemTemp.createTempSync('gift_keys_test');
    appDb = SqliteDatabase(path: join(tmpDir.path, 'app.db'));
    repository = await SqliteKeyRepository(
      appDb,
      MockLoggerRepository(),
    ).initialize();
  });

  tearDown(() => repository.deleteAllKeys());

  tearDownAll(() async {
    await appDb.close();
    tmpDir.deleteSync(recursive: true);
  });

  Future<GiftKeyMeta> saveKey({String name = 'name', DateTime? birthday}) =>
      repository.saveKey(
        GiftKeyDraft(
          name: name,
          birthday: birthday ?? .utc(2025),
          aid: 'F000000001',
          password: '1234',
        ),
      );

  GiftKeyDraft draft({String name = 'name'}) => GiftKeyDraft(
    name: name,
    birthday: .utc(2025),
    aid: 'F000000001',
    password: '1234',
  );

  /// A repository without migrations, so the table is missing.
  SqliteKeyRepository brokenRepository(String name) {
    final db = SqliteDatabase(path: join(tmpDir.path, '$name.db'));
    addTearDown(db.close);

    return SqliteKeyRepository(db, MockLoggerRepository());
  }

  group('initialize', () {
    test('throws KeyStorageException when the database fails.', () async {
      // Never opens, so it needs no close.
      final db = SqliteDatabase(path: join(tmpDir.path, 'missing', 'app.db'));

      await expectLater(
        SqliteKeyRepository(db, MockLoggerRepository()).initialize(),
        throwsA(const KeyStorageException()),
      );
    });
  });

  group('saveKey', () {
    test(
      'throws KeyStorageException and logs no parameters when the database '
      'fails.',
      () async {
        final loggerRepository = MockLoggerRepository();
        final db = SqliteDatabase(path: join(tmpDir.path, 'rejecting.db'));
        addTearDown(db.close);
        final rejecting = await SqliteKeyRepository(
          db,
          loggerRepository,
        ).initialize();
        // Fails after binding, so the exception carries the parameters.
        await db.execute('''
CREATE TRIGGER reject BEFORE INSERT ON key
BEGIN SELECT RAISE(ABORT, 'rejected'); END;
''');

        await expectLater(
          rejecting.saveKey(
            GiftKeyDraft(
              name: 'name',
              birthday: .utc(2025),
              aid: 'F000000001',
              password: 'secret-pin',
            ),
          ),
          throwsA(const KeyStorageException()),
        );
        final error = verify(
          () => loggerRepository.logError(
            any(),
            error: captureAny(named: 'error'),
            stackTrace: any(named: 'stackTrace'),
          ),
        ).captured.single;
        expect(error.toString(), isNot(contains('secret-pin')));
      },
    );
  });

  group('loadKey', () {
    test('throws KeyStorageException when the database fails.', () async {
      await expectLater(
        brokenRepository('broken_load').loadKey(1),
        throwsA(const KeyStorageException()),
      );
    });

    test('reports an invalid stored birthday as a storage failure.', () async {
      final saved = await saveKey();
      await appDb.execute("UPDATE key SET birthday = 'invalid' WHERE id = ?", [
        saved.id,
      ]);

      await expectLater(
        repository.loadKey(saved.id),
        throwsA(const KeyStorageException()),
      );
      await expectLater(
        repository.watchKeyMetas(),
        emitsError(const KeyStorageException()),
      );
    });

    test('loads every saved field, including a leap-day birthday.', () async {
      final meta = await saveKey(birthday: DateTime(2000, 2, 29));

      expect(
        await repository.loadKey(meta.id),
        GiftKey(
          id: meta.id,
          name: 'name',
          birthday: DateTime(2000, 2, 29),
          aid: 'F000000001',
          password: '1234',
        ),
      );
    });

    test(
      'throws KeyNotFoundException when the key does not exist.',
      () => expectLater(
        repository.loadKey(404),
        throwsA(const KeyNotFoundException()),
      ),
    );
  });

  group('updateKey', () {
    test('stores every field and returns the new meta.', () async {
      final saved = await saveKey();
      final meta = await repository.updateKey(
        GiftKeyDraft(
          name: 'new name',
          birthday: DateTime(2001, 2, 3),
          aid: 'F000000002',
          password: '5678',
        ),
        id: saved.id,
      );

      expect(
        meta,
        GiftKeyMeta(
          id: saved.id,
          name: 'new name',
          birthday: DateTime(2001, 2, 3),
        ),
      );
      expect(
        await repository.loadKey(saved.id),
        GiftKey(
          id: saved.id,
          name: 'new name',
          birthday: DateTime(2001, 2, 3),
          aid: 'F000000002',
          password: '5678',
        ),
      );
    });

    test(
      'throws KeyNotFoundException when the key does not exist.',
      () => expectLater(
        repository.updateKey(draft(), id: 404),
        throwsA(const KeyNotFoundException()),
      ),
    );

    test(
      'throws KeyStorageException when the database fails.',
      () => expectLater(
        brokenRepository('broken_update').updateKey(draft(), id: 1),
        throwsA(const KeyStorageException()),
      ),
    );
  });

  group('deleteKey', () {
    test('throws KeyStorageException when the database fails.', () async {
      await expectLater(
        brokenRepository('broken_deleteKey').deleteKey(1),
        throwsA(const KeyStorageException()),
      );
    });

    test('deletes only the given key.', () async {
      final deleted = await saveKey(name: 'deleted');
      final kept = await saveKey(name: 'kept');

      await repository.deleteKey(deleted.id);

      expect(await repository.watchKeyMetas().first, [kept]);
      await expectLater(
        repository.loadKey(deleted.id),
        throwsA(const KeyNotFoundException()),
      );
    });
  });

  group('deleteAllKeys', () {
    test('throws KeyStorageException when the database fails.', () async {
      await expectLater(
        brokenRepository('broken_deleteAllKeys').deleteAllKeys(),
        throwsA(const KeyStorageException()),
      );
    });

    test('deletes all keys without reusing their ids.', () async {
      final deleted = await saveKey();

      await repository.deleteAllKeys();

      expect(await repository.watchKeyMetas().first, isEmpty);
      expect((await saveKey()).id, greaterThan(deleted.id));
    });
  });

  group('watchKeyMetas', () {
    test('emits again after a key is saved.', () async {
      final metas = StreamIterator(repository.watchKeyMetas());
      addTearDown(metas.cancel);

      expect(await metas.moveNext(), isTrue);
      expect(metas.current, isEmpty);

      await saveKey();

      expect(await metas.moveNext(), isTrue);
      expect(metas.current, [
        isA<GiftKeyMeta>().having((m) => m.name, 'name', 'name'),
      ]);
    });

    test('emits again after a key is updated.', () async {
      final saved = await saveKey();
      final metas = StreamIterator(repository.watchKeyMetas());
      addTearDown(metas.cancel);
      expect(await metas.moveNext(), isTrue);

      await repository.updateKey(draft(name: 'new name'), id: saved.id);

      expect(await metas.moveNext(), isTrue);
      expect(metas.current, [
        isA<GiftKeyMeta>().having((m) => m.name, 'name', 'new name'),
      ]);
    });

    test('emits an empty list after deleteAllKeys.', () async {
      await saveKey();
      final metas = StreamIterator(repository.watchKeyMetas());
      addTearDown(metas.cancel);

      expect(await metas.moveNext(), isTrue);
      expect(metas.current, hasLength(1));

      await repository.deleteAllKeys();

      expect(await metas.moveNext(), isTrue);
      expect(metas.current, isEmpty);
    });

    test(
      'emits KeyStorageException when the database fails.',
      () => expectLater(
        brokenRepository('broken_watch').watchKeyMetas(),
        emitsError(const KeyStorageException()),
      ),
    );
  });
}
