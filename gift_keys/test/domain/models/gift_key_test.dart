import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key.dart';

void main() {
  test('toString hides the aid and password.', () {
    final key = GiftKey(
      id: 1,
      name: 'A',
      birthday: DateTime(2025),
      aid: 'F0010203040506',
      password: 'secret',
    );

    expect(key.toString(), isNot(contains('F0010203040506')));
    expect(key.toString(), isNot(contains('secret')));
  });
}
