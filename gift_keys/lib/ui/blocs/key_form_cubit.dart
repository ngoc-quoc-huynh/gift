import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/models/key_meta.dart';
import 'package:gift_keys/domain/use_cases/add_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/delete_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/update_key_use_case.dart';

part 'key_form_state.dart';

class KeyFormCubit extends Cubit<KeyFormState> {
  KeyFormCubit(this._addKey, this._updateKey, this._deleteKey)
    : super(const KeyFormInitial());

  final AddKeyUseCase _addKey;
  final UpdateKeyUseCase _updateKey;
  final DeleteKeyUseCase _deleteKey;

  Future<void> add({
    required String imagePath,
    required String name,
    required DateTime birthday,
    required String aid,
    required String password,
  }) => _run(() async {
    final meta = await _addKey(
      imagePath: imagePath,
      name: name,
      birthday: birthday,
      aid: aid,
      password: password,
    );
    emit(KeyFormLoadOnSuccess(meta));
  });

  Future<void> update({
    required int id,
    required String imagePath,
    required String name,
    required DateTime birthday,
    required String aid,
    required String password,
  }) => _run(() async {
    final meta = await _updateKey(
      id: id,
      imagePath: imagePath,
      name: name,
      birthday: birthday,
      aid: aid,
      password: password,
    );
    emit(KeyFormLoadOnSuccess(meta));
  });

  Future<void> delete(int id) => _run(() async {
    await _deleteKey(id);
    emit(const KeyFormDeleteOnSuccess());
  });

  /// Ignores calls while an operation is running.
  Future<void> _run(Future<void> Function() operation) async {
    if (state is KeyFormLoadInProgress) {
      return;
    }
    emit(const KeyFormLoadInProgress());

    try {
      await operation();
    } on AppException {
      emit(const KeyFormLoadOnFailure());
    }
  }
}
