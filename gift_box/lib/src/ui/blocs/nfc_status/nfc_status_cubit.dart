import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/src/domain/exceptions/app_exception.dart';
import 'package:gift_box/src/domain/use_cases/check_nfc_enabled_use_case.dart';
import 'package:gift_box/src/domain/use_cases/open_nfc_settings_use_case.dart';

part 'nfc_status_state.dart';

/// Knows whether NFC is turned on.
class NfcStatusCubit(
  final CheckNfcEnabledUseCase _checkNfcEnabled,
  final OpenNfcSettingsUseCase _openNfcSettings,
) extends Cubit<NfcStatusState> {
  this : super(const NfcStatusLoadInProgress());

  Future<void> check() async {
    try {
      final isEnabled = await _checkNfcEnabled();
      if (!isClosed) {
        emit(NfcStatusLoadOnSuccess(isEnabled: isEnabled));
      }
    } on AppException {
      if (!isClosed) {
        emit(const NfcStatusLoadOnFailure());
      }
    }
  }

  /// On success the next [check] runs when the app resumes.
  Future<void> openSettings() async {
    try {
      await _openNfcSettings();
    } on AppException {
      if (!isClosed) {
        // Report each failed tap without losing the last known NFC status.
        final status = state;
        emit(const NfcSettingsOpenOnFailure());
        emit(status);
      }
    }
  }
}
