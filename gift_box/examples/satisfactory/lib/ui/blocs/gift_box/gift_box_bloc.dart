import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/use_cases/mark_gift_opened_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/start_emulation_use_case.dart';
import 'package:gift_box_satisfactory/domain/use_cases/vibrate_use_case.dart';

part 'gift_box_event.dart';
part 'gift_box_state.dart';

class GiftBoxBloc(
  final StartEmulationUseCase _startEmulation,
  final VibrateUseCase _vibrate,
  final MarkGiftOpenedUseCase _markGiftOpened,
) extends Bloc<GiftBoxEvent, GiftBoxState> {
  this : super(const GiftBoxIdle()) {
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
    on<GiftBoxIdleEvent>(
      _onGiftBoxIdleEvent,
      transformer: droppable(),
    );
    on<GiftBoxEmulationFailedEvent>(_onGiftBoxEmulationFailedEvent);
  }

  StreamSubscription<NfcStatus>? _sub;

  Future<void> _onGiftBoxInitializeEvent(
    GiftBoxInitializeEvent event,
    Emitter<GiftBoxState> emit,
  ) async {
    // nfc_manager allows only one emulation at a time.
    await _stopEmulation();
    _sub = _startEmulation(aid: event.aid, pin: event.pin).listen(
      (status) => switch (status) {
        .error => add(const GiftBoxOpenWrongEvent()),
        .idle => add(const GiftBoxIdleEvent()),
        .success => add(const GiftBoxOpenCorrectEvent()),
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
    await _tryMarkGiftOpened();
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

  /// The gift opens anyway; it only shows again on the next start.
  Future<void> _tryMarkGiftOpened() async {
    try {
      await _markGiftOpened();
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
