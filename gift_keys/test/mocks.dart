import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:file/file.dart';
import 'package:gift_keys/domain/models/language.dart';
import 'package:gift_keys/domain/repositories/app_info_repository.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';
import 'package:gift_keys/domain/repositories/launcher_repository.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:gift_keys/domain/repositories/nfc_repository.dart';
import 'package:gift_keys/domain/use_cases/add_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/check_nfc_enabled_use_case.dart';
import 'package:gift_keys/domain/use_cases/connect_gift_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/delete_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/load_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/reset_keys_use_case.dart';
import 'package:gift_keys/domain/use_cases/update_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/watch_key_metas_use_case.dart';
import 'package:gift_keys/domain/use_cases/watch_nfc_tags_use_case.dart';
import 'package:gift_keys/ui/blocs/hydrated_value_cubit.dart';
import 'package:gift_keys/ui/blocs/key_cubit.dart';
import 'package:gift_keys/ui/blocs/key_form_cubit.dart';
import 'package:gift_keys/ui/blocs/key_metas_cubit.dart';
import 'package:gift_keys/ui/blocs/nfc_discovery_bloc.dart';
import 'package:gift_keys/ui/blocs/value_cubit.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nfc_manager/nfc_manager.dart';

final class MockDirectory extends Mock implements Directory {}

final class MockImageRepository extends Mock implements ImageRepository {}

final class MockImagePicker extends Mock implements ImagePicker {}

final class MockKeyRepository extends Mock implements KeyRepository {}

final class MockLogger extends Mock implements Logger {}

final class MockLoggerRepository extends Mock implements LoggerRepository {}

final class MockLauncherRepository extends Mock implements LauncherRepository {}

final class MockNfcRepository extends Mock implements NfcRepository {}

final class MockNfcManager extends Mock implements NfcManager {}

final class MockAppInfoRepository extends Mock implements AppInfoRepository {}

final class MockStorage extends Mock implements Storage {}

final class MockStreamSubscription<T> extends Mock
    implements StreamSubscription<T> {}

final class MockKeyCubit extends MockCubit<KeyState> implements KeyCubit {}

final class MockKeyFormCubit extends MockCubit<KeyFormState>
    implements KeyFormCubit {}

final class MockKeyMetasCubit extends MockCubit<KeyMetasState>
    implements KeyMetasCubit {}

final class MockNfcDiscoveryBloc
    extends MockBloc<NfcDiscoveryEvent, NfcDiscoveryState>
    implements NfcDiscoveryBloc {}

final class MockValueCubit<T> extends MockCubit<T> implements ValueCubit<T> {}

final class MockLanguageOptionHydratedValueCubit
    extends MockCubit<LanguageOption>
    implements LanguageOptionHydratedValueCubit {}

final class MockThemeModeHydratedValueCubit extends MockCubit<ThemeMode>
    implements ThemeModeHydratedValueCubit {}

final class MockAddKeyUseCase extends Mock implements AddKeyUseCase {}

final class MockCheckNfcEnabledUseCase extends Mock
    implements CheckNfcEnabledUseCase {}

final class MockConnectGiftKeyUseCase extends Mock
    implements ConnectGiftKeyUseCase {}

final class MockDeleteKeyUseCase extends Mock implements DeleteKeyUseCase {}

final class MockWatchKeyMetasUseCase extends Mock
    implements WatchKeyMetasUseCase {}

final class MockLoadKeyUseCase extends Mock implements LoadKeyUseCase {}

final class MockResetKeysUseCase extends Mock implements ResetKeysUseCase {}

final class MockUpdateKeyUseCase extends Mock implements UpdateKeyUseCase {}

final class MockWatchNfcTagsUseCase extends Mock
    implements WatchNfcTagsUseCase {}
