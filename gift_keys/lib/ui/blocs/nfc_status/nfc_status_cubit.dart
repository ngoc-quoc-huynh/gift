import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/nfc_exception.dart';
import 'package:gift_keys/domain/use_cases/check_nfc_enabled_use_case.dart';

part 'nfc_status_state.dart';

class NfcStatusCubit(final CheckNfcEnabledUseCase _checkNfcEnabled)
    extends Cubit<NfcStatusState> {
  this : super(const NfcStatusLoadInProgress());

  Future<void> check() async {
    try {
      final isEnabled = await _checkNfcEnabled();
      if (!isClosed) emit(NfcStatusLoadOnSuccess(isEnabled: isEnabled));
    } on NfcUnavailableException {
      if (!isClosed) emit(const NfcStatusLoadOnFailure());
    }
  }
}
