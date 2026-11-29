import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/exceptions/launcher_exception.dart';
import 'package:gift_keys/domain/use_cases/clear_cache_use_case.dart';
import 'package:gift_keys/domain/use_cases/load_app_version_use_case.dart';
import 'package:gift_keys/domain/use_cases/open_uri_use_case.dart';
import 'package:gift_keys/domain/use_cases/reset_keys_use_case.dart';
import 'package:gift_keys/ui/resources/config.dart';

part 'settings_state.dart';

class SettingsCubit(
  final ClearCacheUseCase _clearCache,
  final OpenUriUseCase _openUri,
  final ResetKeysUseCase _resetKeys,
  LoadAppVersionUseCase loadAppVersion,
) extends Cubit<SettingsState> {
  this : super(SettingsInitial(version: loadAppVersion()));

  Future<void> clearCache() async {
    _reset();
    try {
      await _clearCache();
      if (!isClosed) emit(SettingsCacheOnSuccess(version: state.version));
    } on AppException {
      if (!isClosed) emit(SettingsCacheOnFailure(version: state.version));
    }
  }

  Future<void> openFeedback() async {
    _reset();
    try {
      await _openUri(Config.githubDiscussionUri);
    } on LauncherException {
      if (!isClosed) emit(SettingsFeedbackOnFailure(version: state.version));
    }
  }

  Future<void> resetKeys() async {
    _reset();
    try {
      await _resetKeys();
      if (!isClosed) emit(SettingsResetOnSuccess(version: state.version));
    } on AppException {
      if (!isClosed) emit(SettingsResetOnFailure(version: state.version));
    }
  }

  void _reset() {
    if (state is! SettingsInitial) {
      emit(SettingsInitial(version: state.version));
    }
  }
}
