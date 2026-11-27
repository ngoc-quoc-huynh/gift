import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/use_cases/open_uri_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final launcherRepository = MockLauncherRepository();
  final useCase = OpenUriUseCase(launcherRepository);

  test('launches the uri.', () async {
    final uri = Uri.https('example.com');
    when(
      () => launcherRepository.launchUri(uri),
    ).thenAnswer((_) => Future<void>.value());

    await expectLater(useCase(uri), completes);
    verify(() => launcherRepository.launchUri(uri)).called(1);
  });
}
