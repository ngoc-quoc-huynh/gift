import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/exceptions/launcher_exception.dart';
import 'package:gift_keys/domain/use_cases/clear_cache_use_case.dart';
import 'package:gift_keys/domain/use_cases/open_uri_use_case.dart';
import 'package:gift_keys/domain/use_cases/reset_keys_use_case.dart';
import 'package:gift_keys/ui/resources/config.dart';

part 'settings_state.dart';

class SettingsCubit(
  final ClearCacheUseCase _clearCache,
  final OpenUriUseCase _openUri,
  final ResetKeysUseCase _resetKeys,
) extends Cubit<SettingsState> {
  this : super(const SettingsInitial());

  Future<void> clearCache() async {
    _reset();
    try {
      await _clearCache();
      if (!isClosed) emit(const SettingsCacheOnSuccess());
    } on AppException {
      if (!isClosed) emit(const SettingsCacheOnFailure());
    }
  }

  Future<void> openFeedback() async {
    _reset();
    try {
      await _openUri(Config.githubDiscussionUri);
    } on LauncherException {
      if (!isClosed) emit(const SettingsFeedbackOnFailure());
    }
  }

  Future<void> resetKeys() async {
    _reset();
    try {
      await _resetKeys();
      if (!isClosed) emit(const SettingsResetOnSuccess());
    } on AppException {
      if (!isClosed) emit(const SettingsResetOnFailure());
    }
  }

  /// Emits [SettingsInitial] between results.
  ///
  /// Equal states are dropped, so a repeated result needs a state in between.
  void _reset() {
    if (state is! SettingsInitial) emit(const SettingsInitial());
  }
}
