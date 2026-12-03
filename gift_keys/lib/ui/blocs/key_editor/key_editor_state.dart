part of 'key_editor_cubit.dart';

sealed class const KeyEditorState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const KeyEditorInitial() extends KeyEditorState;

final class const KeyEditorLoadInProgress() extends KeyEditorState;

final class const KeyEditorLoadOnSuccess(
  final GiftKeyMetaWithImage metaWithImage,
) extends KeyEditorState {
  @override
  List<Object?> get props => [metaWithImage];
}

final class const KeyEditorDeleteOnSuccess() extends KeyEditorState;

final class const KeyEditorLoadOnFailure() extends KeyEditorState;
