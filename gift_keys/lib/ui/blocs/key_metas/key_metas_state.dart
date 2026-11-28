part of 'key_metas_cubit.dart';

@immutable
sealed class const KeyMetasState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const KeyMetasLoadInProgress() extends KeyMetasState;

final class const KeyMetasLoadOnFailure() extends KeyMetasState;

sealed class const KeyMetasOperationState(final List<GiftKeyMeta> metas)
    extends KeyMetasState {
  @override
  List<Object?> get props => [metas];
}

final class const KeyMetasLoadOnSuccess(super.metas)
    extends KeyMetasOperationState;

final class const KeyMetasResetOnSuccess(super.metas)
    extends KeyMetasOperationState;

final class const KeyMetasResetOnFailure(super.metas)
    extends KeyMetasOperationState;
