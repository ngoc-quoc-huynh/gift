import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/models/key.dart';
import 'package:gift_keys/domain/repositories/key_repository.dart';
import 'package:gift_keys/injector.dart';

part 'event.dart';
part 'state.dart';

@visibleForTesting
base mixin TestKeyBlocMixin implements KeyBloc {}

final class KeyBloc extends Bloc<KeyEvent, KeyState> {
  KeyBloc(this._id) : super(const KeyLoadInProgress()) {
    on<KeyInitializeEvent>(_onKeyInitializeEvent, transformer: droppable());
  }

  final int _id;

  static final _keyRepository = Injector.instance<KeyRepository>();

  Future<void> _onKeyInitializeEvent(
    KeyInitializeEvent event,
    Emitter<KeyState> emit,
  ) async {
    emit(const KeyLoadInProgress());

    try {
      final giftKey = await _keyRepository.loadKey(_id);
      emit(KeyLoadOnSuccess(giftKey));
    } on AppException {
      emit(const KeyLoadOnFailure());
    }
  }
}
