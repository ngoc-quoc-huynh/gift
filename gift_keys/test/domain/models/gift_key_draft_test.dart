import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/models/gift_key_draft.dart';

void main() {
  test('toString hides the aid and password.', () {
    final draft = GiftKeyDraft(
      name: 'A',
      birthday: DateTime(2025),
      aid: 'F0010203040506',
      password: 'secret',
    );

    expect(draft.toString(), isNot(contains('F0010203040506')));
    expect(draft.toString(), isNot(contains('secret')));
  });
}
