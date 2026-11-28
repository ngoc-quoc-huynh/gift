import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/language.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/static/i18n/translations.g.dart';
import 'package:gift_keys/static/resources/theme.dart';
import 'package:gift_keys/ui/blocs/hydrated_value_cubit.dart';
import 'package:gift_keys/ui/router/config.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Injector.setupLogger();
  _registerErrorHandlers(Injector.instance<LoggerRepository>());
  await Future.wait([
    Injector.setupDependencies(),
    RiveNative.init(),
  ]);
  runApp(TranslationProvider(child: const App()));
}

void _registerErrorHandlers(LoggerRepository loggerRepository) {
  FlutterError.onError = (details) => loggerRepository.logError(
    details.exceptionAsString(),
    error: details.exception,
    stackTrace: details.stack,
  );
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    loggerRepository.logError(
      'Uncaught error.',
      error: error,
      stackTrace: stackTrace,
    );

    return true;
  };
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LanguageOptionHydratedValueCubit>(
          create: (_) => LanguageOptionHydratedValueCubit(),
        ),
        BlocProvider<ThemeModeHydratedValueCubit>(
          create: (_) => ThemeModeHydratedValueCubit(),
        ),
      ],
      child: const _Body(),
    );
  }
}

class _Body extends StatefulWidget {
  const _Body();

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  @override
  void initState() {
    super.initState();
    _onLanguageOptionChanged(
      context,
      context.read<LanguageOptionHydratedValueCubit>().state,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = context.textTheme;

    return BlocListener<LanguageOptionHydratedValueCubit, LanguageOption>(
      listener: _onLanguageOptionChanged,
      child: BlocBuilder<ThemeModeHydratedValueCubit, ThemeMode>(
        builder: (context, themeMode) => MaterialApp.router(
          title: context.t.appName,
          theme: CustomTheme.lightTheme(textTheme),
          darkTheme: CustomTheme.darkTheme(textTheme),
          themeMode: themeMode,
          locale: TranslationProvider.of(context).flutterLocale,
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          routerConfig: GoRouterConfig.routes,
        ),
      ),
    );
  }

  void _onLanguageOptionChanged(BuildContext _, LanguageOption option) =>
      LocaleSettings.setLocaleSync(switch (option) {
        LanguageOption.english => AppLocale.en,
        LanguageOption.german => AppLocale.de,
        LanguageOption.system => AppLocaleUtils.findDeviceLocale(),
      });
}
