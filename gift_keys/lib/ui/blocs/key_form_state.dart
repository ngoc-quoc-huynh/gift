part of 'key_form_cubit.dart';

@immutable
sealed class const KeyFormState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const KeyFormInitial() extends KeyFormState;

final class const KeyFormLoadInProgress() extends KeyFormState;

final class const KeyFormLoadOnSuccess(final GiftKeyMeta meta)
    extends KeyFormState {
  @override
  List<Object?> get props => [meta];
}

final class const KeyFormDeleteOnSuccess() extends KeyFormState;

final class const KeyFormLoadOnFailure() extends KeyFormState;
