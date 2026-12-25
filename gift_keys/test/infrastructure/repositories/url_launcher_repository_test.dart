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
  final uri = Uri.https('example.com', '/path', {'email': 'secret'});
  final onlySchemeAndHost = allOf(
    contains('https://example.com'),
    isNot(contains('path')),
    isNot(contains('secret')),
  );

  setUpAll(() {
    registerFallbackValue(const LaunchOptions());
    final previous = UrlLauncherPlatform.instance;
    UrlLauncherPlatform.instance = platform;
    addTearDown(() => UrlLauncherPlatform.instance = previous);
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

  group('launchUri', () {
    test(
      'launches the uri in an external app and logs only its scheme and host.',
      () async {
        whenLaunch().thenAnswer((_) async => true);

        await repository.launchUri(uri);

        final message = verify(
          () => loggerRepository.logInfo(captureAny()),
        ).captured.single;
        expect(message, onlySchemeAndHost);
      },
    );

    test(
      'throws LauncherException and logs only scheme and host when no app '
      'can launch the uri.',
      () async {
        whenLaunch().thenAnswer((_) async => false);

        await expectLater(
          repository.launchUri(uri),
          throwsA(const LauncherException()),
        );
        final message = verify(
          () => loggerRepository.logWarning(captureAny()),
        ).captured.single;
        expect(message, onlySchemeAndHost);
      },
    );

    test(
      'throws LauncherException and logs only scheme and host when the '
      'platform fails.',
      () async {
        final exception = PlatformException(code: 'error');
        whenLaunch().thenThrow(exception);

        await expectLater(
          repository.launchUri(uri),
          throwsA(const LauncherException()),
        );
        final message = verify(
          () => loggerRepository.logError(
            captureAny(),
            error: exception,
            stackTrace: any(named: 'stackTrace'),
          ),
        ).captured.single;
        expect(message, onlySchemeAndHost);
      },
    );
  });
}
