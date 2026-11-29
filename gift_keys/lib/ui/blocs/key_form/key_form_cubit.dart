import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/domain/use_cases/add_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/delete_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/update_key_use_case.dart';

part 'key_form_state.dart';

class KeyFormCubit(
  final AddKeyUseCase _addKey,
  final UpdateKeyUseCase _updateKey,
  final DeleteKeyUseCase _deleteKey,
) extends Cubit<KeyFormState> {
  this : super(const KeyFormInitial());

  Future<void> add({
    required String imagePath,
    required String name,
    required DateTime birthday,
    required String aid,
    required String password,
  }) => _run(
    () async => KeyFormLoadOnSuccess(
      await _addKey(
        imagePath: imagePath,
        name: name,
        birthday: birthday,
        aid: aid,
        password: password,
      ),
    ),
  );

  Future<void> update({
    required int id,
    required String imagePath,
    required String name,
    required DateTime birthday,
    required String aid,
    required String password,
  }) => _run(
    () async => KeyFormLoadOnSuccess(
      await _updateKey(
        id: id,
        imagePath: imagePath,
        name: name,
        birthday: birthday,
        aid: aid,
        password: password,
      ),
    ),
  );

  Future<void> delete(int id) => _run(() async {
    await _deleteKey(id);
    return const KeyFormDeleteOnSuccess();
  });

  Future<void> _run(Future<KeyFormState> Function() operation) async {
    if (state is KeyFormLoadInProgress) {
      return;
    }
    emit(const KeyFormLoadInProgress());

    try {
      final result = await operation();
      if (!isClosed) emit(result);
    } catch (error, stackTrace) {
      if (!isClosed) emit(const KeyFormLoadOnFailure());
      if (error is! AppException) Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
