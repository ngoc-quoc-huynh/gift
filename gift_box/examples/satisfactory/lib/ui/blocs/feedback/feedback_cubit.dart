import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/use_cases/open_uri_use_case.dart';

part 'feedback_state.dart';

class FeedbackCubit(final OpenUriUseCase _openUri)
    extends Cubit<FeedbackState> {
  this : super(const FeedbackInitial());

  Future<void> openFeedback(Uri uri) async {
    emit(const FeedbackOpenInProgress());
    try {
      await _openUri(uri);
      if (!isClosed) {
        emit(const FeedbackInitial());
      }
    } on AppException {
      if (!isClosed) {
        emit(const FeedbackOpenOnFailure());
      }
    }
  }
}
