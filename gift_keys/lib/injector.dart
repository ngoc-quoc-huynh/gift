import 'package:file/local.dart';
import 'package:get_it/get_it.dart';
import 'package:gift_keys/domain/repositories/app_info_repository.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';
import 'package:gift_keys/domain/repositories/launcher_repository.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:gift_keys/domain/repositories/nfc_repository.dart';
import 'package:gift_keys/domain/use_cases/add_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/check_nfc_enabled_use_case.dart';
import 'package:gift_keys/domain/use_cases/clear_cache_use_case.dart';
import 'package:gift_keys/domain/use_cases/connect_gift_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/delete_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/discard_picked_image_use_case.dart';
import 'package:gift_keys/domain/use_cases/load_app_version_use_case.dart';
import 'package:gift_keys/domain/use_cases/load_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/open_uri_use_case.dart';
import 'package:gift_keys/domain/use_cases/pick_image_use_case.dart';
import 'package:gift_keys/domain/use_cases/reset_keys_use_case.dart';
import 'package:gift_keys/domain/use_cases/update_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/watch_key_metas_use_case.dart';
import 'package:gift_keys/domain/use_cases/watch_nfc_tags_use_case.dart';
import 'package:gift_keys/infrastructure/repositories/console_logger_repository.dart';
import 'package:gift_keys/infrastructure/repositories/file_image_repository.dart';
import 'package:gift_keys/infrastructure/repositories/nfc_manager_nfc_repository.dart';
import 'package:gift_keys/infrastructure/repositories/package_info_app_info_repository.dart';
import 'package:gift_keys/infrastructure/repositories/sqlite_key_repository.dart';
import 'package:gift_keys/infrastructure/repositories/url_launcher_launcher_repository.dart';
import 'package:gift_keys/ui/blocs/app_version/app_version_cubit.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/blocs/key_editor/key_editor_cubit.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/blocs/nfc_status/nfc_status_cubit.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite_async/sqlite_async.dart';

final class const Injector._() {
  static final GetIt instance = .instance;

  /// Registers the logger first, so startup errors can be logged.
  static void setupLogger() => instance.registerLazySingleton<LoggerRepository>(
    () => ConsoleLoggerRepository(
      Logger(printer: PrettyPrinter(stackTraceBeginIndex: 1, methodCount: 4)),
    ),
  );

  static Future<void> setupDependencies() async {
    final (appDirectory, tmpDirectory) = await (
      getApplicationDocumentsDirectory(),
      getTemporaryDirectory(),
    ).wait;
    const fileSystem = LocalFileSystem();
    final appDir = fileSystem.directory(appDirectory.path);
    final tmpDir = fileSystem.directory(tmpDirectory.path);

    instance
      ..registerSingletonAsync<AppInfoRepository>(
        () async =>
            PackageInfoAppInfoRepository(await PackageInfo.fromPlatform()),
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
        () => UrlLauncherLauncherRepository(instance<LoggerRepository>()),
      )
      ..registerLazySingleton<NfcRepository>(
        () => NfcManagerNfcRepository(
          const NfcManager(),
          instance<LoggerRepository>(),
        ),
      );
    _registerUseCases();
    _registerBlocs();
    final (_, storage) = await (
      instance.allReady(),
      HydratedStorage.build(
        storageDirectory: HydratedStorageDirectory(appDir.path),
      ),
    ).wait;
    HydratedBloc.storage = storage;
  }

  static void _registerUseCases() => instance
    ..registerFactory(() => AddKeyUseCase(instance(), instance()))
    ..registerFactory(() => CheckNfcEnabledUseCase(instance()))
    ..registerFactory(() => ClearCacheUseCase(instance()))
    ..registerFactory(() => ConnectGiftKeyUseCase(instance()))
    ..registerFactory(() => DeleteKeyUseCase(instance(), instance()))
    ..registerFactory(() => LoadAppVersionUseCase(instance()))
    ..registerFactory(() => LoadKeyUseCase(instance(), instance()))
    ..registerFactory(() => OpenUriUseCase(instance()))
    ..registerFactory(() => PickImageUseCase(instance()))
    ..registerFactory(() => DiscardPickedImageUseCase(instance()))
    ..registerFactory(() => ResetKeysUseCase(instance(), instance()))
    ..registerFactory(() => UpdateKeyUseCase(instance(), instance()))
    ..registerFactory(() => WatchKeyMetasUseCase(instance(), instance()))
    ..registerFactory(() => WatchNfcTagsUseCase(instance()));

  static void _registerBlocs() => instance
    ..registerFactory(() => AppVersionCubit(instance()))
    ..registerFactory(() => ImageCubit(instance(), instance()))
    ..registerFactory(() => KeyCubit(instance()))
    ..registerFactory(() => KeyEditorCubit(instance(), instance(), instance()))
    ..registerFactory(() => KeyMetasCubit(instance()))
    ..registerFactory(() => NfcDiscoveryBloc(instance(), instance()))
    ..registerFactory(() => NfcStatusCubit(instance()))
    ..registerFactory(() => SettingsCubit(instance(), instance(), instance()));
}
