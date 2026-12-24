import 'package:flutter_test/flutter_test.dart';

import '../../../utils.dart';

void main() {
  for (final (duration, label) in const [
    (
      Duration(days: 12, hours: 7, minutes: 42, seconds: 59),
      '12 days, 7 hours, 42 minutes',
    ),
    (Duration(days: 1, minutes: 1), '1 day, 1 minute'),
    (Duration(hours: 1), '1 hour'),
    (Duration(minutes: 1), '1 minute'),
    (Duration(seconds: 59), 'Less than a minute'),
  ]) {
    test(
      'describes $duration as $label.',
      () => expect(countdownLabels.describe(duration), label),
    );
  }
}
