import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/use_cases/clear_cache_use_case.dart';
import 'package:gift_keys/domain/use_cases/load_app_version_use_case.dart';
import 'package:gift_keys/domain/use_cases/open_uri_use_case.dart';
import 'package:gift_keys/static/config.dart';

part 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(
    this._clearCache,
    this._openUri,
    LoadAppVersionUseCase loadAppVersion,
  ) : super(SettingsState(version: loadAppVersion()));

  final ClearCacheUseCase _clearCache;
  final OpenUriUseCase _openUri;

  Future<void> clearCache() => _clearCache();

  Future<void> openFeedback() => _openUri(Config.githubDiscussionUri);
}
