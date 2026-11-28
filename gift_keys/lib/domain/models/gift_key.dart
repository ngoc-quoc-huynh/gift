import 'package:equatable/equatable.dart';

final class const GiftKey({
  required final int id,
  required final String name,
  required final DateTime birthday,
  required final String aid,
  required final String password,
}) extends Equatable {
  @override
  List<Object?> get props => [id, name, birthday, aid, password];

  /// Keeps [aid] and [password] out of logs and test output.
  @override
  bool get stringify => false;
}
