import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/exceptions/app_exception.dart';
import 'package:gift_keys/domain/models/gift_key_draft.dart';
import 'package:gift_keys/domain/models/gift_key_meta_with_image.dart';
import 'package:gift_keys/domain/use_cases/add_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/delete_key_use_case.dart';
import 'package:gift_keys/domain/use_cases/update_key_use_case.dart';

part 'key_editor_state.dart';

class KeyEditorCubit(
  final AddKeyUseCase _addKey,
  final UpdateKeyUseCase _updateKey,
  final DeleteKeyUseCase _deleteKey,
) extends Cubit<KeyEditorState> {
  this : super(const KeyEditorInitial());

  Future<void> add(GiftKeyDraft draft, {required String imagePath}) => _run(
    () async =>
        KeyEditorLoadOnSuccess(await _addKey(draft, imagePath: imagePath)),
  );

  Future<void> update(
    GiftKeyDraft draft, {
    required int id,
    required String imagePath,
  }) => _run(
    () async => KeyEditorLoadOnSuccess(
      await _updateKey(draft, id: id, imagePath: imagePath),
    ),
  );

  Future<void> delete(int id) => _run(() async {
    await _deleteKey(id);
    return const KeyEditorDeleteOnSuccess();
  });

  Future<void> _run(Future<KeyEditorState> Function() operation) async {
    if (state is KeyEditorLoadInProgress) {
      return;
    }
    emit(const KeyEditorLoadInProgress());

    try {
      final result = await operation();
      if (!isClosed) emit(result);
    } catch (error, stackTrace) {
      if (!isClosed) emit(const KeyEditorLoadOnFailure());
      if (error is! AppException) Error.throwWithStackTrace(error, stackTrace);
    }
  }
}
