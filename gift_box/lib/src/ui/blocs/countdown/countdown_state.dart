part of 'countdown_cubit.dart';

sealed class const CountdownState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const CountdownLoadInProgress() extends CountdownState;

final class const CountdownRunning(final Duration remainingTime)
    extends CountdownState {
  @override
  List<Object?> get props => [remainingTime];
}

final class const CountdownFinished() extends CountdownState;
