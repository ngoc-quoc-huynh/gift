/// Localized text for the countdown and its button.
///
/// Return only the unit name from [days], [hours], and [minutes], such as
/// `day` or `days`. The countdown adds the number.
class const CountdownLabels({
  required final String openGift,
  required final String lessThanAMinute,
  required final String Function(int count) days,
  required final String Function(int count) hours,
  required final String Function(int count) minutes,
}) {
  /// Formats [remainingTime] for screen readers without seconds or zero units.
  ///
  /// Returns [lessThanAMinute] when fewer than 60 seconds remain.
  String describe(Duration remainingTime) {
    if (remainingTime.inMinutes < 1) {
      return lessThanAMinute;
    }

    final d = remainingTime.inDays;
    final h = remainingTime.inHours % 24;
    final m = remainingTime.inMinutes % 60;

    return [
      if (d > 0) '$d ${days(d)}',
      if (h > 0) '$h ${hours(h)}',
      if (m > 0) '$m ${minutes(m)}',
    ].join(', ');
  }
}
