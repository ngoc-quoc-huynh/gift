/// Clock formatting for a countdown that displays days separately.
extension DurationExtension on Duration {
  /// Formats the time within a day as `HH:mm:ss`, or `mm:ss` in the final hour.
  String toClock() => [
    if (inHours > 0) inHours % 24,
    inMinutes % 60,
    inSeconds % 60,
  ].map((part) => part.toString().padLeft(2, '0')).join(':');
}
