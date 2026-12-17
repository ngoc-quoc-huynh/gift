import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/use_cases/open_uri_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  test('opens the uri.', () async {
    final launcherRepository = MockLauncherRepository();
    final uri = Uri.parse('https://example.com');
    when(
      () => launcherRepository.openUri(uri),
    ).thenAnswer((_) => Future<void>.value());

    await OpenUriUseCase(launcherRepository).call(uri);

    verify(() => launcherRepository.openUri(uri)).called(1);
  });
}
