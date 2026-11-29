part of 'key_metas_cubit.dart';

sealed class const KeyMetasState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const KeyMetasLoadInProgress() extends KeyMetasState;

final class const KeyMetasLoadOnFailure() extends KeyMetasState;

final class const KeyMetasLoadOnSuccess(
  final List<GiftKeyMetaWithImage> metasWithImage,
) extends KeyMetasState {
  @override
  List<Object?> get props => [metasWithImage];
}
