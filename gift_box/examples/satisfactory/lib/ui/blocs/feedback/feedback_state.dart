part of 'feedback_cubit.dart';

sealed class const FeedbackState() extends Equatable {
  @override
  List<Object?> get props => [];
}

final class const FeedbackInitial() extends FeedbackState;

final class const FeedbackOpenInProgress() extends FeedbackState;

final class const FeedbackOpenOnFailure() extends FeedbackState;
