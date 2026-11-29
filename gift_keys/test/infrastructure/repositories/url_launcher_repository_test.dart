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

  When<Future<bool>> whenLaunch([Uri? launched]) => when(
    () => platform.launchUrl(
      (launched ?? uri).toString(),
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

  group('logs only scheme and host', () {
    final privateUri = Uri.https('example.com', '/path', {'email': 'secret'});
    final logged = isA<String>()
        .having((m) => m, 'message', contains('https://example.com'))
        .having((m) => m, 'message', isNot(contains('path')))
        .having((m) => m, 'message', isNot(contains('secret')));

    test('on success.', () async {
      whenLaunch(privateUri).thenAnswer((_) async => true);

      await repository.launchUri(privateUri);

      final message = verify(
        () => loggerRepository.logInfo(captureAny()),
      ).captured.single;
      expect(message, logged);
    });

    test('when no app can launch it.', () async {
      whenLaunch(privateUri).thenAnswer((_) async => false);

      await expectLater(
        repository.launchUri(privateUri),
        throwsA(const LauncherException()),
      );

      final message = verify(
        () => loggerRepository.logWarning(captureAny()),
      ).captured.single;
      expect(message, logged);
    });

    test('on PlatformException.', () async {
      whenLaunch(privateUri).thenThrow(PlatformException(code: 'error'));

      await expectLater(
        repository.launchUri(privateUri),
        throwsA(const LauncherException()),
      );

      final message = verify(
        () => loggerRepository.logError(
          captureAny(),
          error: any(named: 'error'),
          stackTrace: any(named: 'stackTrace'),
        ),
      ).captured.single;
      expect(message, logged);
    });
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
