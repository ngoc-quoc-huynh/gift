import 'package:flutter/foundation.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/key.dart' as domain;
import 'package:gift_keys/domain/models/key_meta.dart' as domain;
import 'package:gift_keys/domain/repositories/key_repository.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:gift_keys/infrastructure/dtos/gift_key_dto.dart';
import 'package:gift_keys/infrastructure/dtos/gift_key_meta_dto.dart';
import 'package:intl/intl.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlite_async/sqlite_async.dart';

final class SqliteKeyRepository implements KeyRepository {
  const SqliteKeyRepository(this._db, this._loggerRepository);

  final SqliteDatabase _db;
  final LoggerRepository _loggerRepository;

  Future<SqliteKeyRepository> initialize() async {
    await _db.initialize();
    final migrations = SqliteMigrations()
      ..createDatabase = _createDatabaseMigration
      ..add(_createDatabaseMigration);
    await migrations.migrate(_db);
    _loggerRepository.logInfo('SQLite database initialized.');

    return this;
  }

  @override
  Stream<List<domain.GiftKeyMeta>> watchKeyMetas() => _db
      .watch('''
SELECT id,
       name,
       birthday
FROM $_tableName;
    ''')
      .map((result) {
        final metas = result
            .map((json) => GiftKeyMetaDto.fromJson(json).toDomain())
            .toList();
        _loggerRepository.logInfo('Loaded ${metas.length} key metas.');

        return metas;
      })
      .handleError(
        (Object e, StackTrace stackTrace) => _fail(
          'Failed to load key metas.',
          e as Exception,
          stackTrace,
        ),
        test: (e) => e is SqliteException || e is FormatException,
      );

  @override
  Future<domain.GiftKey> loadKey(int id) async {
    try {
      final json = await _db.getOptional(
        '''
SELECT id,
       name,
       birthday,
       aid,
       password
FROM $_tableName
WHERE id = ?;
    ''',
        [id],
      );

      if (json == null) {
        throw const KeyNotFoundException();
      }

      final key = GiftKeyDto.fromJson(json).toDomain();
      _loggerRepository.logInfo('Loaded key: $id');

      return key;
    } on SqliteException catch (e, stackTrace) {
      _fail('Failed to load key: $id', e, stackTrace);
    } on FormatException catch (e, stackTrace) {
      _fail('Failed to load key: $id', e, stackTrace);
    }
  }

  @override
  Future<domain.GiftKeyMeta> saveKey({
    required String name,
    required DateTime birthday,
    required String aid,
    required String password,
  }) async {
    try {
      final result = await _db.execute(
        '''
INSERT INTO $_tableName (
  name,
  birthday,
  aid,
  password
)
VALUES (?, ?, ?, ?)
RETURNING 
  id,
  name,
  birthday;
''',
        [name, _dateFormat.format(birthday), aid, password],
      );

      final meta = GiftKeyMetaDto.fromJson(result.first).toDomain();
      _loggerRepository.logInfo('Saved key meta: $meta');

      return meta;
    } on SqliteException catch (e, stackTrace) {
      _fail('Failed to save key meta.', e, stackTrace);
    } on FormatException catch (e, stackTrace) {
      _fail('Failed to save key meta.', e, stackTrace);
    }
  }

  @override
  Future<void> deleteKeys() async {
    try {
      await _db.writeTransaction((tx) async {
        await tx.execute('DELETE FROM $_tableName;');
        await tx.execute(
          'DELETE FROM sqlite_sequence WHERE name = ?;',
          [_tableName],
        );
      });

      _loggerRepository.logInfo('Deleted all keys.');
    } on SqliteException catch (e, stackTrace) {
      _fail('Failed to delete all keys.', e, stackTrace);
    }
  }

  @override
  Future<void> deleteKey(int id) async {
    try {
      await _db.execute(
        '''
  DELETE FROM $_tableName
  WHERE id = ?;
  ''',
        [id],
      );

      _loggerRepository.logInfo('Deleted key: $id');
    } on SqliteException catch (e, stackTrace) {
      _fail('Failed to delete key: $id.', e, stackTrace);
    }
  }

  @override
  Future<domain.GiftKeyMeta> updateKey({
    required int id,
    required String name,
    required DateTime birthday,
    required String aid,
    required String password,
  }) async {
    try {
      final result = await _db.execute(
        '''
UPDATE $_tableName
SET 
  name = ?,
  birthday = ?,
  aid = ?,
  password = ?
WHERE id = ?
RETURNING 
  id,
  name,
  birthday;
''',
        [
          name,
          _dateFormat.format(birthday),
          aid,
          password,
          id,
        ],
      );

      final meta = GiftKeyMetaDto.fromJson(result.first).toDomain();
      _loggerRepository.logInfo('Updated key meta: $meta');

      return meta;
    } on SqliteException catch (e, stackTrace) {
      _fail('Failed to update key meta: $id.', e, stackTrace);
    } on FormatException catch (e, stackTrace) {
      _fail('Failed to update key meta: $id.', e, stackTrace);
    }
  }

  Never _fail(String message, Exception e, StackTrace stackTrace) {
    _loggerRepository.logException(
      message,
      exception: withoutParameters(e),
      stackTrace: stackTrace,
    );
    Error.throwWithStackTrace(const KeyStorageException(), stackTrace);
  }

  /// Removes statement parameters, which can contain the key password.
  @visibleForTesting
  static Exception withoutParameters(Exception e) => switch (e) {
    SqliteException() => SqliteException(
      extendedResultCode: e.extendedResultCode,
      message: e.message,
      explanation: e.explanation,
      operation: e.operation,
    ),
    _ => e,
  };

  static const _tableName = 'key';
  static final _dateFormat = DateFormat('yyyy-MM-dd');
  static final _createDatabaseMigration = SqliteMigration(
    1,
    (tx) => tx.execute(_createTable),
  );
  static const _createTable =
      '''
CREATE TABLE IF NOT EXISTS $_tableName (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(50) NOT NULL,
    birthday CHAR(10) NOT NULL,
    aid VARCHAR(50) NOT NULL,
    password VARCHAR(255) NOT NULL
);
''';
}
