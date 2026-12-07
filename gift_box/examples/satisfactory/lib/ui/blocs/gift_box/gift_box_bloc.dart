import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/use_cases/start_emulation_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/vibrate_use_case.dart';

part 'gift_box_event.dart';
part 'gift_box_state.dart';

class GiftBoxBloc extends Bloc<GiftBoxEvent, GiftBoxState> {
  GiftBoxBloc(this._startEmulation, this._vibrate)
    : super(const GiftBoxIdle()) {
    on<GiftBoxInitializeEvent>(
      _onGiftBoxInitializeEvent,
      transformer: droppable(),
    );
    on<GiftBoxOpenCorrectEvent>(
      _onGiftBoxOpenCorrectEvent,
      transformer: droppable(),
    );
    on<GiftBoxOpenWrongEvent>(
      _onGiftBoxOpenWrongEvent,
      transformer: droppable(),
    );
    on<GiftBoxIdleEvent>(_onGiftBoxIdleEvent, transformer: droppable());
    on<GiftBoxEmulationFailedEvent>(_onGiftBoxEmulationFailedEvent);
  }

  final StartEmulationUseCase _startEmulation;
  final VibrateUseCase _vibrate;
  StreamSubscription<NfcStatus>? _sub;

  Future<void> _onGiftBoxInitializeEvent(
    GiftBoxInitializeEvent event,
    Emitter<GiftBoxState> emit,
  ) async {
    // nfc_manager allows only one emulation at a time.
    await _stopEmulation();
    _sub = _startEmulation(aid: event.aid, pin: event.pin).listen(
      (status) => switch (status) {
        NfcStatus.error => add(const GiftBoxOpenWrongEvent()),
        NfcStatus.idle => add(const GiftBoxIdleEvent()),
        NfcStatus.success => add(const GiftBoxOpenCorrectEvent()),
      },
      onError: (Object error, StackTrace stackTrace) {
        add(const GiftBoxEmulationFailedEvent());
        if (error is! AppException) {
          Error.throwWithStackTrace(error, stackTrace);
        }
      },
    );
  }

  Future<void> _onGiftBoxEmulationFailedEvent(
    GiftBoxEmulationFailedEvent event,
    Emitter<GiftBoxState> emit,
  ) async {
    await _stopEmulation();
    emit(const GiftBoxEmulationOnFailure());
  }

  Future<void> _onGiftBoxOpenCorrectEvent(
    GiftBoxOpenCorrectEvent event,
    Emitter<GiftBoxState> emit,
  ) async {
    await _stopEmulation();
    unawaited(_tryVibrate());
    emit(const GiftBoxOpenOnSuccess());
    emit(const GiftBoxIdle());
  }

  void _onGiftBoxOpenWrongEvent(
    GiftBoxOpenWrongEvent event,
    Emitter<GiftBoxState> emit,
  ) {
    unawaited(_tryVibrate());
    emit(const GiftBoxOpenOnFailure());
    emit(const GiftBoxIdle());
  }

  void _onGiftBoxIdleEvent(
    GiftBoxIdleEvent event,
    Emitter<GiftBoxState> emit,
  ) => emit(const GiftBoxIdle());

  /// Vibration is optional feedback, so a failure is only logged.
  Future<void> _tryVibrate() async {
    try {
      await _vibrate();
    } on AppException {
      return;
    }
  }

  Future<void> _stopEmulation() async {
    await _sub?.cancel();
    _sub = null;
  }

  @override
  Future<void> close() async {
    await _stopEmulation();
    await super.close();
  }
}
