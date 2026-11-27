import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/models/key_meta.dart';
import 'package:gift_keys/domain/repositories/image_repository.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';
import 'package:gift_keys/injector.dart';

part 'event.dart';
part 'state.dart';

base mixin TestKeyFormBlocMixin implements KeyFormBloc {}

final class KeyFormBloc extends Bloc<KeyFormEvent, KeyFormState> {
  KeyFormBloc() : super(const KeyFormInitial()) {
    on<KeyFormAddEvent>(_onKeyFormAddEvent, transformer: droppable());
    on<KeyFormUpdateEvent>(_onKeyFormUpdateEvent, transformer: droppable());
    on<KeyFormDeleteEvent>(_onKeyFormDeleteEvent, transformer: droppable());
  }

  static final _imageRepository = Injector.instance<ImageRepository>();
  static final _keyRepository = Injector.instance<KeyRepository>();

  Future<void> _onKeyFormAddEvent(
    KeyFormAddEvent event,
    Emitter<KeyFormState> emit,
  ) async {
    emit(const KeyFormLoadInProgress());

    try {
      final newMeta = await _keyRepository.saveKey(
        name: event.name,
        birthday: event.birthday,
        aid: event.aid,
        password: event.password,
      );
      await _imageRepository.moveImageToAppDir(event.imagePath, newMeta.id);

      emit(KeyFormLoadOnSuccess(newMeta));
    } on KeyStorageException {
      emit(const KeyFormLoadOnFailure());
    }
  }

  Future<void> _onKeyFormUpdateEvent(
    KeyFormUpdateEvent event,
    Emitter<KeyFormState> emit,
  ) async {
    emit(const KeyFormLoadInProgress());

    try {
      final id = event.id;
      // ignore: avoid-dynamic, since we want to parallelize these futures.
      final [newMeta, _] = await Future.wait<dynamic>([
        _keyRepository.updateKey(
          id: id,
          name: event.name,
          birthday: event.birthday,
          aid: event.aid,
          password: event.password,
        ),
        _imageRepository.moveImageToAppDir(event.imagePath, id),
      ]);

      emit(KeyFormLoadOnSuccess(newMeta as GiftKeyMeta));
    } on KeyStorageException {
      emit(const KeyFormLoadOnFailure());
    }
  }

  Future<void> _onKeyFormDeleteEvent(
    KeyFormDeleteEvent event,
    Emitter<KeyFormState> emit,
  ) async {
    emit(const KeyFormLoadInProgress());

    try {
      final id = event.id;
      await Future.wait([
        _keyRepository.deleteKey(id),
        _imageRepository.deleteImage(id),
      ]);

      emit(KeyFormDeleteOnSuccess(id));
    } on KeyStorageException {
      emit(const KeyFormLoadOnFailure());
    }
  }
}
