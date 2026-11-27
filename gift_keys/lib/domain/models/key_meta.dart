import 'package:equatable/equatable.dart';

final class GiftKeyMeta extends Equatable implements Comparable<GiftKeyMeta> {
  const GiftKeyMeta({
    required this.id,
    required this.name,
    required this.birthday,
  });

  final int id;
  final String name;
  final DateTime birthday;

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
