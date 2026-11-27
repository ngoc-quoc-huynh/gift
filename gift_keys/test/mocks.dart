import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:file/file.dart';
import 'package:gift_keys/domain/blocs/hydrated_value/cubit.dart';
import 'package:gift_keys/domain/blocs/key/bloc.dart';
import 'package:gift_keys/domain/blocs/key_form/bloc.dart';
import 'package:gift_keys/domain/blocs/key_metas/bloc.dart';
import 'package:gift_keys/domain/blocs/nfc_discovery/bloc.dart';
import 'package:gift_keys/domain/blocs/value/cubit.dart';
import 'package:gift_keys/domain/repositories/app_info_repository.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';
import 'package:gift_keys/domain/repositories/launcher_repository.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:gift_keys/domain/repositories/nfc_repository.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';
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

final class MockKeyBloc extends MockBloc<KeyEvent, KeyState>
    with TestKeyBlocMixin {}

final class MockKeyFormBloc extends MockBloc<KeyFormEvent, KeyFormState>
    with TestKeyFormBlocMixin {}

final class MockKeyMetasBloc extends MockBloc<KeyMetasEvent, KeyMetasState>
    with TestKeyMetasBlocMixin {}

final class MockNfcDiscoveryBloc
    extends MockBloc<NfcDiscoveryEvent, NfcDiscoveryState>
    with TestNfcDiscoveryBlocMixin {}

final class MockValueCubit<T> extends MockCubit<T> with TestValueCubit<T> {}

final class MockLanguageOptionHydratedValueCubit extends Mock
    with TestLanguageOptionHydratedValueCubitMixin {}

final class MockThemeModeHydratedValueCubit extends Mock
    with TestThemeModeHydratedValueCubitMixin {}
