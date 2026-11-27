import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/models/key.dart';
import 'package:gift_keys/domain/use_cases/load_key_use_case.dart';

part 'key_state.dart';

class KeyCubit extends Cubit<KeyState> {
  KeyCubit(this._loadKey) : super(const KeyLoadInProgress());

  final LoadKeyUseCase _loadKey;

  Future<void> load(int id) async {
    emit(const KeyLoadInProgress());

    try {
      emit(KeyLoadOnSuccess(await _loadKey(id)));
    } on AppException {
      emit(const KeyLoadOnFailure());
    }
  }
}
