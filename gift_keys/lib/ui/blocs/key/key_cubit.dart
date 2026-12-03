import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/models/gift_key_with_image.dart';
import 'package:gift_keys/domain/use_cases/load_key_use_case.dart';

part 'key_state.dart';

class KeyCubit(final LoadKeyUseCase _loadKey) extends Cubit<KeyState> {
  this : super(const KeyLoadInProgress());

  Future<void> load(int id) async {
    if (state case KeyLoadOnSuccess(:final keyWithImage)) {
      emit(KeyReloadInProgress(keyWithImage));
    }
    try {
      final keyWithImage = await _loadKey(id);
      if (!isClosed) emit(KeyLoadOnSuccess(keyWithImage));
    } catch (error, stackTrace) {
      if (!isClosed) emit(const KeyLoadOnFailure());
      if (error is! AppException) Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
