import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/use_cases/open_uri_use_case.dart';

part 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._openUri) : super(const SettingsInitial());

  final OpenUriUseCase _openUri;

  Future<void> openFeedback(Uri uri) async {
    _reset();
    try {
      await _openUri(uri);
    } on AppException {
      if (!isClosed) {
        emit(const SettingsFeedbackOnFailure());
      }
    }
  }

  /// Equal states are dropped, so a repeated result needs a state in between.
  void _reset() {
    if (state is! SettingsInitial) {
      emit(const SettingsInitial());
    }
  }
}
