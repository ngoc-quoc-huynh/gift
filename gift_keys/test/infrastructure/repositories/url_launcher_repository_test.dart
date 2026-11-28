import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/launcher_exception.dart';
import 'package:gift_keys/infrastructure/repositories/url_launcher_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../mocks.dart';

void main() {
  final platform = MockUrlLauncherPlatform();
  final loggerRepository = MockLoggerRepository();
  final repository = UrlLauncherRepository(loggerRepository);
  final uri = Uri.https('example.com');

  setUpAll(() {
    registerFallbackValue(const LaunchOptions());
    UrlLauncherPlatform.instance = platform;
  });

  tearDown(() {
    reset(platform);
    reset(loggerRepository);
  });

  When<Future<bool>> whenLaunch() => when(
    () => platform.launchUrl(
      uri.toString(),
      any(
        that: isA<LaunchOptions>().having(
          (options) => options.mode,
          'mode',
          PreferredLaunchMode.externalApplication,
        ),
      ),
    ),
  );

  test('launches the uri in an external app.', () async {
    whenLaunch().thenAnswer((_) async => true);

    await expectLater(repository.launchUri(uri), completes);
    verify(() => loggerRepository.logInfo(any())).called(1);
  });

  test('throws LauncherException if no app can launch the uri.', () async {
    whenLaunch().thenAnswer((_) async => false);

    await expectLater(
      repository.launchUri(uri),
      throwsA(const LauncherException()),
    );
    verify(() => loggerRepository.logWarning(any())).called(1);
  });

  test(
    'throws LauncherException if PlatformException is thrown.',
    () async {
      final exception = PlatformException(code: 'error');
      whenLaunch().thenThrow(exception);

      await expectLater(
        repository.launchUri(uri),
        throwsA(const LauncherException()),
      );
      verify(
        () => loggerRepository.logError(
          any(),
          error: exception,
          stackTrace: any(named: 'stackTrace'),
        ),
      ).called(1);
    },
  );
}
