import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/nfc_exception.dart';
import 'package:gift_keys/domain/use_cases/connect_gift_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/watch_nfc_tags_use_case.dart';

part 'nfc_discovery_event.dart';
part 'nfc_discovery_state.dart';

class NfcDiscoveryBloc(
  final WatchNfcTagsUseCase _watchNfcTags,
  final ConnectGiftKeyUseCase _connectGiftKey,
) extends Bloc<NfcDiscoveryEvent, NfcDiscoveryState> {
  this : super(const NfcDiscoveryLoadInProgress()) {
    on<NfcDiscoveryInitializeEvent>(
      _onNfcDiscoveryInitializeEvent,
      transformer: droppable(),
    );
    on<NfcDiscoverySendCommandEvent>(
      _onNfcDiscoverySendCommandEvent,
      transformer: droppable(),
    );
    on<NfcDiscoveryPauseEvent>(
      _onNfcDiscoveryPauseEvent,
      transformer: droppable(),
    );
    on<NfcDiscoveryResumeEvent>(
      _onNfcDiscoveryResumeEvent,
      transformer: droppable(),
    );
    on<NfcDiscoveryFailEvent>(
      _onNfcDiscoveryFailEvent,
      transformer: droppable(),
    );
  }

  StreamSubscription<void>? _sub;

  Future<void> _onNfcDiscoveryInitializeEvent(
    NfcDiscoveryInitializeEvent event,
    Emitter<NfcDiscoveryState> emit,
  ) async {
    emit(const NfcDiscoveryLoadInProgress());

    await _cancelSub();
    emit(
      NfcDiscoveryConnectInProgress(aid: event.aid, password: event.password),
    );

    _sub = _watchNfcTags().listen(
      (_) => add(const NfcDiscoverySendCommandEvent()),
      onError: _onWatchNfcTagsError,
    );
  }

  void _onWatchNfcTagsError(Object error, StackTrace stackTrace) {
    if (error is! NfcUnavailableException) {
      Error.throwWithStackTrace(error, stackTrace);
    }

    add(const NfcDiscoveryFailEvent());
  }

  Future<void> _onNfcDiscoverySendCommandEvent(
    NfcDiscoverySendCommandEvent event,
    Emitter<NfcDiscoveryState> emit,
  ) async {
    if (state case NfcDiscoveryConnectInProgress(:final aid, :final password)) {
      emit(NfcDiscoveryConnectInProgress(aid: aid, password: password));

      try {
        final isConnected = await _connectGiftKey(aid: aid, password: password);
        if (!isConnected) {
          emit(NfcDiscoveryConnectOnFailure(aid: aid, password: password));
          return;
        }

        emit(NfcDiscoveryConnectOnSuccess(aid: aid, password: password));
        await _cancelSub();
      } on NfcConnectionException {
        emit(NfcDiscoveryConnectOnFailure(aid: aid, password: password));
      }
    }
  }

  void _onNfcDiscoveryPauseEvent(
    NfcDiscoveryPauseEvent event,
    Emitter<NfcDiscoveryState> emit,
  ) {
    if (state is NfcDiscoveryConnectInProgress &&
        state is! NfcDiscoveryConnectOnSuccess) {
      _sub?.pause();
    }
  }

  void _onNfcDiscoveryResumeEvent(
    NfcDiscoveryResumeEvent event,
    Emitter<NfcDiscoveryState> emit,
  ) {
    if (state is NfcDiscoveryConnectInProgress &&
        state is! NfcDiscoveryConnectOnSuccess) {
      _sub?.resume();
    }
  }

  Future<void> _onNfcDiscoveryFailEvent(
    NfcDiscoveryFailEvent event,
    Emitter<NfcDiscoveryState> emit,
  ) async {
    await _cancelSub();
    emit(const NfcDiscoveryLoadOnFailure());
  }

  Future<void> _cancelSub() async {
    await _sub?.cancel();
    _sub = null;
  }

  @override
  Future<void> close() async {
    await _cancelSub();
    await super.close();
  }
}
