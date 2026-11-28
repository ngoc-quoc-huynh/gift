import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/utils/date_time_extension.dart';

void main() {
  group('formatDate', () {
    final dateTime = DateTime(2025, 1, 2);

    test(
      'returns German format.',
      () => expect(dateTime.formatDate(.de), '02.01.2025'),
    );

    test(
      'returns English format.',
      () => expect(dateTime.formatDate(.en), '01/02/2025'),
    );
  });
}
