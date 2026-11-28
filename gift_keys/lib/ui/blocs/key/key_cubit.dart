import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/models/gift_key.dart';
import 'package:gift_keys/domain/use_cases/load_key_use_case.dart';

part 'key_state.dart';

class KeyCubit(final LoadKeyUseCase _loadKey) extends Cubit<KeyState> {
  this : super(const KeyLoadInProgress());

  Future<void> load(int id) async {
    try {
      final giftKey = await _loadKey(id);
      if (!isClosed) emit(KeyLoadOnSuccess(giftKey));
    } on AppException {
      if (!isClosed) emit(const KeyLoadOnFailure());
    }
  }
}
