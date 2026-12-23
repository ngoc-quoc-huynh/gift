import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';

part 'gift_box_state.dart';

class GiftBoxCubit(final StartEmulationUseCase _startEmulation)
    extends Cubit<GiftBoxState> {
  this : super(const GiftBoxWaiting());

  StreamSubscription<NfcStatus>? _subscription;

  Future<void> start({required String aid, required String pin}) async {
    // nfc_manager allows only one emulation at a time.
    await _stopEmulation();
    if (isClosed) {
      return;
    }
    _subscription = _startEmulation(aid: aid, pin: pin).listen(
      (status) {
        switch (status) {
          case .error:
            emit(
              GiftBoxWrongKey(
                switch (state) {
                  GiftBoxWrongKey(:final count) => count + 1,
                  GiftBoxWaiting() ||
                  GiftBoxOpened() ||
                  GiftBoxEmulationOnFailure() => 1,
                },
              ),
            );
          case .idle:
            // Idle follows a lost connection and would hide the wrong key
            // message.
            break;
          case .success:
            emit(const GiftBoxOpened());
            unawaited(_stopEmulation());
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        emit(const GiftBoxEmulationOnFailure());
        unawaited(_stopEmulation());
        if (error is! AppException) {
          Error.throwWithStackTrace(error, stackTrace);
        }
      },
    );
  }

  Future<void> _stopEmulation() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  @override
  Future<void> close() async {
    await _stopEmulation();
    await super.close();
  }
}
