import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/domain/use_cases/reset_keys_use_case.dart';
import 'package:gift_keys/domain/use_cases/watch_key_metas_use_case.dart';

part 'key_metas_state.dart';

class KeyMetasCubit(
  final WatchKeyMetasUseCase _watchKeyMetas,
  final ResetKeysUseCase _resetKeys,
) extends Cubit<KeyMetasState> {
  this : super(const KeyMetasLoadInProgress());

  StreamSubscription<List<GiftKeyMetaWithImage>>? _subscription;

  Future<void> watch() async {
    await _subscription?.cancel();
    _subscription = _watchKeyMetas().listen(
      (metasWithImage) => emit(KeyMetasLoadOnSuccess(metasWithImage)),
      onError: (Object error, StackTrace stackTrace) {
        emit(const KeyMetasLoadOnFailure());
        if (error is! AppException) {
          Error.throwWithStackTrace(error, stackTrace);
        }
      },
    );
  }

  Future<void> reset() async {
    // The stream may emit during the reset, so read the latest list after it.
    try {
      await _resetKeys();
      if (state case KeyMetasOperationState(:final metasWithImage)) {
        emit(KeyMetasResetOnSuccess(metasWithImage));
      }
    } on AppException {
      if (state case KeyMetasOperationState(:final metasWithImage)) {
        emit(KeyMetasResetOnFailure(metasWithImage));
      }
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
