import 'package:equatable/equatable.dart';

/// A saved key without its credentials.
final class const GiftKeyMeta({
  required final int id,
  required final String name,
  required final DateTime birthday,
}) extends Equatable implements Comparable<GiftKeyMeta> {
  /// Sorts the youngest first, then by name ignoring case, then by id.
  @override
  int compareTo(GiftKeyMeta other) {
    final byBirthday = other.birthday.compareTo(birthday);
    if (byBirthday != 0) return byBirthday;

    final byName = name.toLowerCase().compareTo(other.name.toLowerCase());
    if (byName != 0) return byName;

    return id.compareTo(other.id);
  }

  @override
  List<Object?> get props => [id, name, birthday];

  /// Keeps [name] and [birthday] out of logs and test output.
  @override
  bool get stringify => false;
}
