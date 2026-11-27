import 'dart:async';

import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/key_meta.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';
import 'package:gift_keys/injector.dart';
import 'package:material_ui/material_ui.dart';

part 'event.dart';
part 'state.dart';

@visibleForTesting
base mixin TestKeyMetasBlocMixin implements KeyMetasBloc {}

final class KeyMetasBloc extends Bloc<KeyMetasEvent, KeyMetasState> {
  KeyMetasBloc() : super(const KeyMetasLoadInProgress()) {
    on<KeyMetasInitializeEvent>(
      _onKeyMetasInitializeEvent,
      transformer: droppable(),
    );
    on<KeyMetasAddEvent>(_onKeyMetasAddEvent, transformer: droppable());
    on<KeyMetasDeleteEvent>(_onKeyMetasDeleteEvent, transformer: droppable());
    on<KeyMetasUpdateEvent>(_onKeyMetasUpdateEvent, transformer: droppable());
    on<KeyMetasResetEvent>(_onKeyMetasResetEvent, transformer: droppable());
  }

  static final _imageRepository = Injector.instance<ImageRepository>();
  static final _keyRepository = Injector.instance<KeyRepository>();

  Future<void> _onKeyMetasInitializeEvent(
    KeyMetasInitializeEvent event,
    Emitter<KeyMetasState> emit,
  ) async {
    emit(const KeyMetasLoadInProgress());

    try {
      final metas = await _keyRepository.loadKeyMetas();
      emit(KeyMetasLoadOnSuccess(metas.sorted(_compareGiftKeyMetas)));
    } on KeyStorageException {
      emit(const KeyMetasLoadOnFailure());
    }
  }

  void _onKeyMetasAddEvent(
    KeyMetasAddEvent event,
    Emitter<KeyMetasState> emit,
  ) {
    if (state case KeyMetasOperationState(:final metas)) {
      final newMeta = event.meta;
      final insertIndex = metas.lowerBound(newMeta, _compareGiftKeyMetas);
      final newMetas = [...metas]..insert(insertIndex, newMeta);

      emit(KeyMetasAddOnSuccess(insertIndex, newMetas));
    }
  }

  void _onKeyMetasDeleteEvent(
    KeyMetasDeleteEvent event,
    Emitter<KeyMetasState> emit,
  ) {
    if (state case KeyMetasOperationState(:final metas)) {
      final id = event.id;
      emit(
        KeyMetasDeleteOnSuccess(
          List.of(metas)..removeWhere((meta) => meta.id == id),
        ),
      );
    }
  }

  void _onKeyMetasUpdateEvent(
    KeyMetasUpdateEvent event,
    Emitter<KeyMetasState> emit,
  ) {
    if (state case KeyMetasOperationState(:final metas)) {
      final newMeta = event.meta;
      final newMetas = List.of(metas)
        ..removeWhere((meta) => meta.id == newMeta.id);
      final insertIndex = newMetas.lowerBound(newMeta, _compareGiftKeyMetas);
      newMetas.insert(insertIndex, newMeta);

      emit(KeyMetasUpdateOnSuccess(insertIndex, newMetas));
    }
  }

  Future<void> _onKeyMetasResetEvent(
    KeyMetasResetEvent event,
    Emitter<KeyMetasState> emit,
  ) async {
    if (state case KeyMetasOperationState(:final metas)) {
      emit(const KeyMetasLoadInProgress());

      try {
        await Future.wait([
          _keyRepository.deleteKeys(),
          _imageRepository.deleteAllImages(),
        ]);

        emit(const KeyMetasLoadOnSuccess([]));
      } on KeyStorageException {
        emit(KeyMetasResetOnFailure(metas));
      }
    }
  }

  static int _compareGiftKeyMetas(GiftKeyMeta a, GiftKeyMeta b) {
    final dateComparison = b.birthday.compareTo(a.birthday);

    return switch (dateComparison) {
      0 => a.name.compareTo(b.name),
      _ => dateComparison,
    };
  }
}
