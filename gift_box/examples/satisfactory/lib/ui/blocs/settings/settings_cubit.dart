import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/use_cases/open_uri_use_case.dart';

part 'settings_state.dart';

class SettingsCubit(final OpenUriUseCase _openUri)
    extends Cubit<SettingsState> {
  this : super(const SettingsInitial());

  Future<void> openFeedback(Uri uri) async {
    emit(const SettingsFeedbackInProgress());
    try {
      await _openUri(uri);
      if (!isClosed) {
        emit(const SettingsInitial());
      }
    } on AppException {
      if (!isClosed) {
        emit(const SettingsFeedbackOnFailure());
      }
    }
  }
}
