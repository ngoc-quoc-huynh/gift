import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/use_cases/check_nfc_enabled_use_case.dart';

part 'nfc_status_state.dart';

class NfcStatusCubit(final CheckNfcEnabledUseCase _checkNfcEnabled)
    extends Cubit<NfcStatusState> {
  this : super(const NfcStatusLoadInProgress());

  Future<void> check() async =>
      emit(NfcStatusLoadOnSuccess(isEnabled: await _checkNfcEnabled()));
}
