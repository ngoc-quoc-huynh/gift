import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/use_cases/load_app_version_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/open_uri_use_case.dart';

part 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._openUri, LoadAppVersionUseCase loadAppVersion)
    : super(SettingsState(version: loadAppVersion()));

  final OpenUriUseCase _openUri;

  Future<void> openFeedback(Uri uri) => _openUri(uri);
}
