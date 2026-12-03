import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/gift_key.dart' as domain;
import 'package:gift_keys/domain/models/gift_key_meta.dart' as domain;
import 'package:gift_keys/domain/repositories/key_repository.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:gift_keys/infrastructure/dtos/gift_key_dto.dart';
import 'package:gift_keys/infrastructure/dtos/gift_key_meta_dto.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlite_async/sqlite_async.dart';

final class const SqliteKeyRepository(
  final SqliteDatabase _db,
  final LoggerRepository _loggerRepository,
) implements KeyRepository {
  Future<SqliteKeyRepository> initialize() async {
    try {
      await _db.initialize();
      final migrations = SqliteMigrations()
        ..createDatabase = _createDatabaseMigration
        ..add(_createDatabaseMigration);
      await migrations.migrate(_db);
    } on SqliteException catch (e, stackTrace) {
      _fail('Failed to initialize the database.', e, stackTrace);
    }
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
      _loggerRepository.logInfo('Loaded key: $id.');

      return key;
    } on SqliteException catch (e, stackTrace) {
      _fail('Failed to load key: $id.', e, stackTrace);
    } on FormatException catch (e, stackTrace) {
      _fail('Failed to load key: $id.', e, stackTrace);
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
        [name, _formatDate(birthday), aid, password],
      );

      final meta = GiftKeyMetaDto.fromJson(result.first).toDomain();
      _loggerRepository.logInfo('Saved key: ${meta.id}.');

      return meta;
    } on SqliteException catch (e, stackTrace) {
      _fail('Failed to save key.', e, stackTrace);
    } on FormatException catch (e, stackTrace) {
      _fail('Failed to save key.', e, stackTrace);
    }
  }

  @override
  Future<domain.GiftKeyMeta> updateKey(domain.GiftKey key) async {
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
          key.name,
          _formatDate(key.birthday),
          key.aid,
          key.password,
          key.id,
        ],
      );

      if (result.isEmpty) {
        throw const KeyNotFoundException();
      }

      final meta = GiftKeyMetaDto.fromJson(result.first).toDomain();
      _loggerRepository.logInfo('Updated key: ${meta.id}.');

      return meta;
    } on SqliteException catch (e, stackTrace) {
      _fail('Failed to update key: ${key.id}.', e, stackTrace);
    } on FormatException catch (e, stackTrace) {
      _fail('Failed to update key: ${key.id}.', e, stackTrace);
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

      _loggerRepository.logInfo('Deleted key: $id.');
    } on SqliteException catch (e, stackTrace) {
      _fail('Failed to delete key: $id.', e, stackTrace);
    }
  }

  @override
  Future<void> deleteAllKeys() async {
    try {
      await _db.writeTransaction((tx) async {
        // Without WHERE, SQLite truncates the table without an update hook,
        // so watchKeyMetas would not emit.
        await tx.execute('DELETE FROM $_tableName WHERE true;');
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

  Never _fail(String message, Exception e, StackTrace stackTrace) {
    _loggerRepository.logError(
      message,
      error: _withoutParameters(e),
      stackTrace: stackTrace,
    );
    Error.throwWithStackTrace(const KeyStorageException(), stackTrace);
  }

  /// Removes statement parameters, which can contain the key password.
  static Exception _withoutParameters(Exception e) => switch (e) {
    SqliteException() => SqliteException(
      extendedResultCode: e.extendedResultCode,
      message: e.message,
      explanation: e.explanation,
      operation: e.operation,
      causingStatement: e.causingStatement,
    ),
    _ => e,
  };

  /// Formats as `yyyy-MM-dd` without locale, so [DateTime.parse] reads it back.
  static String _formatDate(DateTime date) =>
      date.toIso8601String().split('T').first;

  static const _tableName = 'key';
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
