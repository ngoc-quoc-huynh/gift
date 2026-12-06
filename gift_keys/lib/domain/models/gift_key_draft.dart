import 'package:equatable/equatable.dart';

/// The fields of a key that is not saved yet, or of its edit.
final class const GiftKeyDraft({
  required final String name,
  required final DateTime birthday,
  required final String aid,
  required final String password,
}) extends Equatable {
  @override
  List<Object?> get props => [name, birthday, aid, password];

  /// Keeps [aid] and [password] out of logs and test output.
  @override
  bool get stringify => false;
}
