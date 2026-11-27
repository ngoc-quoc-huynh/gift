import 'dart:io' as io;

import 'package:file/file.dart';
import 'package:file/local.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/interfaces/logger.dart';
import 'package:gift_keys/infrastructure/repositories/sqlite_async.dart';
import 'package:gift_keys/injector.dart';

import '../../mocks.dart';

void main() {
  late io.Directory tmpDir;
  late SqliteAsyncRepository repository;

  setUpAll(() async {
    tmpDir = io.Directory.systemTemp.createTempSync('gift_keys_test');
    Injector.instance
      ..registerSingleton<Directory>(
        const LocalFileSystem().directory(tmpDir.path),
        instanceName: 'appDir',
      )
      ..registerSingleton<LoggerApi>(MockLoggerApi());
    repository = await const SqliteAsyncRepository().initialize();
  });

  tearDownAll(() async {
    await Injector.instance.reset();
    tmpDir.deleteSync(recursive: true);
  });

  test('deleteKeys removes all keys.', () async {
    await repository.saveKey(
      name: 'name',
      birthday: DateTime.utc(2025),
      aid: 'F000000001',
      password: '1234',
    );

    await repository.deleteKeys();

    expect(await repository.loadKeyMetas(), isEmpty);
  });

  test(
    'loadKey throws KeyNotFoundException if key does not exist.',
    () => expect(
      () => repository.loadKey(404),
      throwsA(const KeyNotFoundException()),
    ),
  );
}
