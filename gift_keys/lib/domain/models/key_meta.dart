import 'package:equatable/equatable.dart';

final class const GiftKeyMeta({
  required final int id,
  required final String name,
  required final DateTime birthday,
}) extends Equatable implements Comparable<GiftKeyMeta> {
  /// Sorts younger birthdays first, then by name.
  @override
  int compareTo(GiftKeyMeta other) => switch (other.birthday.compareTo(
    birthday,
  )) {
    0 => name.compareTo(other.name),
    final result => result,
  };

  @override
  List<Object?> get props => [id, name, birthday];
}
