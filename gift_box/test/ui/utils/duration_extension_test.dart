import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/src/ui/utils/duration_extension.dart';

void main() {
  for (final (duration, clock) in const [
    (Duration(days: 12, hours: 7, minutes: 42, seconds: 18), '07:42:18'),
    (Duration(days: 1), '00:00:00'),
    (Duration(hours: 1), '01:00:00'),
    (Duration(minutes: 59, seconds: 59), '59:59'),
    (Duration(seconds: 1), '00:01'),
  ]) {
    test(
      'formats $duration as $clock.',
      () => expect(duration.toClock(), clock),
    );
  }
}
