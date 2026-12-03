import 'package:bloc_test/bloc_test.dart';
import 'package:file/file.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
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
import 'package:gift_keys/ui/blocs/app_version/app_version_cubit.dart';
import 'package:gift_keys/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_keys/ui/blocs/image/image_cubit.dart';
import 'package:gift_keys/ui/blocs/key/key_cubit.dart';
import 'package:gift_keys/ui/blocs/key_editor/key_editor_cubit.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:gift_keys/ui/blocs/language_option.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/blocs/nfc_status/nfc_status_cubit.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

final class MockDirectory() extends Mock implements Directory;

final class MockFile() extends Mock implements File;

final class MockFileSystem() extends Mock implements FileSystem;

final class MockImageRepository() extends Mock implements ImageRepository;

final class MockImagePicker() extends Mock implements ImagePicker;

final class MockFlutterImageCompressPlatform()
    extends Mock
    implements FlutterImageCompressPlatform;

final class MockKeyRepository() extends Mock implements KeyRepository;

final class MockLogger() extends Mock implements Logger;

final class MockLoggerRepository() extends Mock implements LoggerRepository;

final class MockLauncherRepository() extends Mock implements LauncherRepository;

final class MockUrlLauncherPlatform()
    extends Mock
    with MockPlatformInterfaceMixin
    implements UrlLauncherPlatform;

final class MockNfcRepository() extends Mock implements NfcRepository;

final class MockNfcManager() extends Mock implements NfcManager;

final class MockAppInfoRepository() extends Mock implements AppInfoRepository;

final class MockStorage() extends Mock implements Storage;

final class MockKeyCubit() extends MockCubit<KeyState> implements KeyCubit;

final class MockKeyFormCubit()
    extends MockCubit<KeyEditorState>
    implements KeyEditorCubit;

final class MockKeyMetasCubit()
    extends MockCubit<KeyMetasState>
    implements KeyMetasCubit;

final class MockNfcDiscoveryBloc()
    extends MockBloc<NfcDiscoveryEvent, NfcDiscoveryState>
    implements NfcDiscoveryBloc;

final class MockNfcStatusCubit()
    extends MockCubit<NfcStatusState>
    implements NfcStatusCubit;

final class MockLanguageOptionHydratedValueCubit()
    extends MockCubit<LanguageOption>
    implements LanguageOptionHydratedValueCubit;

final class MockThemeModeHydratedValueCubit()
    extends MockCubit<ThemeMode>
    implements ThemeModeHydratedValueCubit;

final class MockAddKeyUseCase() extends Mock implements AddKeyUseCase;

final class MockCheckNfcEnabledUseCase()
    extends Mock
    implements CheckNfcEnabledUseCase;

final class MockConnectGiftKeyUseCase()
    extends Mock
    implements ConnectGiftKeyUseCase;

final class MockDeleteKeyUseCase() extends Mock implements DeleteKeyUseCase;

final class MockWatchKeyMetasUseCase()
    extends Mock
    implements WatchKeyMetasUseCase;

final class MockLoadKeyUseCase() extends Mock implements LoadKeyUseCase;

final class MockResetKeysUseCase() extends Mock implements ResetKeysUseCase;

final class MockUpdateKeyUseCase() extends Mock implements UpdateKeyUseCase;

final class MockWatchNfcTagsUseCase()
    extends Mock
    implements WatchNfcTagsUseCase;

final class MockClearCacheUseCase() extends Mock implements ClearCacheUseCase;

final class MockLoadAppVersionUseCase()
    extends Mock
    implements LoadAppVersionUseCase;

final class MockOpenUriUseCase() extends Mock implements OpenUriUseCase;

final class MockPickImageUseCase() extends Mock implements PickImageUseCase;

final class MockDiscardPickedImageUseCase()
    extends Mock
    implements DiscardPickedImageUseCase;

final class MockImageCubit()
    extends MockCubit<ImageState>
    implements ImageCubit;

final class MockAppVersionCubit()
    extends MockCubit<String>
    implements AppVersionCubit;

final class MockSettingsCubit()
    extends MockCubit<SettingsState>
    implements SettingsCubit;
