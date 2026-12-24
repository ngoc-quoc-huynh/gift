part of 'countdown_cubit.dart';

/// Progress toward the time when the gift becomes available.
sealed class const CountdownState() extends Equatable {
  @override
  List<Object?> get props => [];
}

/// The remaining time is not known yet.
final class const CountdownLoadInProgress() extends CountdownState;

/// A countdown with a positive [remainingTime].
final class const CountdownRunning(final Duration remainingTime)
    extends CountdownState {
  @override
  List<Object?> get props => [remainingTime];
}

/// The target time has arrived or passed.
final class const CountdownFinished() extends CountdownState;
