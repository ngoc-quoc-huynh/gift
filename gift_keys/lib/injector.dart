import 'package:file/local.dart';
import 'package:get_it/get_it.dart';
import 'package:gift_keys/domain/repositories/app_info_repository.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';
import 'package:gift_keys/domain/repositories/launcher_repository.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:gift_keys/domain/repositories/nfc_repository.dart';
import 'package:gift_keys/infrastructure/repositories/console_logger_repository.dart';
import 'package:gift_keys/infrastructure/repositories/file_image_repository.dart';
import 'package:gift_keys/infrastructure/repositories/nfc_manager_nfc_repository.dart';
import 'package:gift_keys/infrastructure/repositories/platform_app_info_repository.dart';
import 'package:gift_keys/infrastructure/repositories/sqlite_key_repository.dart';
import 'package:gift_keys/infrastructure/repositories/url_launcher_repository.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite_async/sqlite_async.dart';

final class Injector {
  const Injector._();

  static final GetIt instance = GetIt.instance;

  static Future<void> setupDependencies() async {
    final (appDirectory, tmpDirectory) = await (
      getApplicationDocumentsDirectory(),
      getTemporaryDirectory(),
    ).wait;
    const fileSystem = LocalFileSystem();
    final appDir = fileSystem.directory(appDirectory.path);
    final tmpDir = fileSystem.directory(tmpDirectory.path);

    instance
      ..registerLazySingleton<LoggerRepository>(
        () => ConsoleLoggerRepository(
          Logger(
            printer: PrettyPrinter(stackTraceBeginIndex: 2, methodCount: 4),
          ),
        ),
      )
      ..registerSingletonAsync<AppInfoRepository>(
        () async => PlatformAppInfoRepository(await PackageInfo.fromPlatform()),
      )
      ..registerLazySingleton<ImageRepository>(
        () => FileImageRepository(
          imagePicker: ImagePicker(),
          fileSystem: fileSystem,
          appDir: appDir,
          tmpDir: tmpDir,
          loggerRepository: instance<LoggerRepository>(),
        ),
      )
      ..registerSingletonAsync<KeyRepository>(
        () => SqliteKeyRepository(
          SqliteDatabase(path: join(appDir.path, 'app.db')),
          instance<LoggerRepository>(),
        ).initialize(),
      )
      ..registerLazySingleton<LauncherRepository>(
        () => UrlLauncherRepository(instance<LoggerRepository>()),
      )
      ..registerLazySingleton<NfcRepository>(
        () => NfcManagerNfcRepository(
          const NfcManager(),
          instance<LoggerRepository>(),
        ),
      );
    await instance.allReady();

    HydratedBloc.storage = await HydratedStorage.build(
      storageDirectory: HydratedStorageDirectory(appDir.path),
    );
  }
}
