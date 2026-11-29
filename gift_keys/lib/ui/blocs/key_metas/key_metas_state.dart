part of 'key_metas_cubit.dart';

sealed class const KeyMetasState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const KeyMetasLoadInProgress() extends KeyMetasState;

final class const KeyMetasLoadOnFailure() extends KeyMetasState;

sealed class const KeyMetasOperationState(
  final List<GiftKeyMetaWithImage> metasWithImage,
) extends KeyMetasState {
  @override
  List<Object?> get props => [metasWithImage];
}

final class const KeyMetasLoadOnSuccess(super.metasWithImage)
    extends KeyMetasOperationState;

final class const KeyMetasResetOnSuccess(super.metasWithImage)
    extends KeyMetasOperationState;

final class const KeyMetasResetOnFailure(super.metasWithImage)
    extends KeyMetasOperationState;
