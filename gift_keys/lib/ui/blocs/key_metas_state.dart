part of 'key_metas_cubit.dart';

@immutable
sealed class KeyMetasState extends Equatable {
  const KeyMetasState();

  @override
  List<Object?> get props => [];
}

final class KeyMetasLoadInProgress extends KeyMetasState {
  const KeyMetasLoadInProgress();
}

final class KeyMetasLoadOnFailure extends KeyMetasState {
  const KeyMetasLoadOnFailure();
}

sealed class KeyMetasOperationState extends KeyMetasState {
  const KeyMetasOperationState(this.metas);

  final List<GiftKeyMeta> metas;

  @override
  List<Object?> get props => [metas];
}

final class KeyMetasLoadOnSuccess extends KeyMetasOperationState {
  const KeyMetasLoadOnSuccess(super.metas);
}

final class KeyMetasResetOnSuccess extends KeyMetasOperationState {
  const KeyMetasResetOnSuccess(super.metas);
}

final class KeyMetasResetOnFailure extends KeyMetasOperationState {
  const KeyMetasResetOnFailure(super.metas);
}
