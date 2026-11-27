import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:file/file.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/models/key_meta.dart';
import 'package:gift_keys/domain/use_cases/load_image_use_case.dart';
import 'package:gift_keys/domain/use_cases/reset_keys_use_case.dart';
import 'package:gift_keys/domain/use_cases/watch_key_metas_use_case.dart';

part 'key_metas_state.dart';

class KeyMetasCubit extends Cubit<KeyMetasState> {
  KeyMetasCubit(this._watchKeyMetas, this._resetKeys, this._loadImage)
    : super(const KeyMetasLoadInProgress());

  final WatchKeyMetasUseCase _watchKeyMetas;
  final ResetKeysUseCase _resetKeys;
  final LoadImageUseCase _loadImage;
  StreamSubscription<List<GiftKeyMeta>>? _subscription;

  Future<void> watch() async {
    await _subscription?.cancel();
    _subscription = _watchKeyMetas().listen(
      (metas) => emit(KeyMetasLoadOnSuccess(metas)),
      onError: (Object error, StackTrace stackTrace) {
        if (error is! AppException) {
          Error.throwWithStackTrace(error, stackTrace);
        }
        emit(const KeyMetasLoadOnFailure());
      },
    );
  }

  Future<void> reset() async {
    if (state case KeyMetasOperationState(:final metas)) {
      try {
        await _resetKeys();
      } on AppException {
        emit(KeyMetasResetOnFailure(metas));
      }
    }
  }

  File image(int id) => _loadImage(id);

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
