import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/use_cases/check_nfc_enabled_use_case.dart';

part 'nfc_status_state.dart';

class NfcStatusCubit extends Cubit<NfcStatusState> {
  NfcStatusCubit(this._checkNfcEnabled)
    : super(const NfcStatusLoadInProgress());

  final CheckNfcEnabledUseCase _checkNfcEnabled;

  Future<void> check() async =>
      emit(NfcStatusLoadOnSuccess(isEnabled: await _checkNfcEnabled()));
}
