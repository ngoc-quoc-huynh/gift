import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/repositories/logger_repository.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_keys/ui/blocs/language_option.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/resources/theme.dart';
import 'package:gift_keys/ui/router/go_router_config.dart';
import 'package:gift_keys/ui/widgets/error_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Injector.setupLogger();
  _registerErrorHandlers();
  try {
    await Future.wait([
      Injector.setupDependencies(),
      RiveNative.init(),
    ]);
  } on Object catch (error, stackTrace) {
    Injector.instance<LoggerRepository>().logError(
      'Failed to start.',
      error: error,
      stackTrace: stackTrace,
    );
    LocaleSettings.useDeviceLocaleSync();
    runApp(
      TranslationProvider(
        child: const StartupErrorApp(),
      ),
    );
    return;
  }
  runApp(
    TranslationProvider(
      child: const App(),
    ),
  );
}

void _registerErrorHandlers() {
  final loggerRepository = Injector.instance<LoggerRepository>();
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

class const StartupErrorApp({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: context.t.appName,
    theme: CustomTheme.lightTheme,
    darkTheme: CustomTheme.darkTheme,
    locale: TranslationProvider.of(context).flutterLocale,
    supportedLocales: AppLocaleUtils.supportedLocales,
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(
      body: ErrorText(
        text: context.t.general.error,
      ),
    ),
  );
}

class const App({super.key}) extends StatelessWidget {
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

class const _Body() extends StatefulWidget {
  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState() extends State<_Body> {
  @override
  void initState() {
    super.initState();
    _onLanguageOptionChanged(
      context,
      context.read<LanguageOptionHydratedValueCubit>().state,
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<LanguageOptionHydratedValueCubit, LanguageOption>(
        listener: _onLanguageOptionChanged,
        child: BlocBuilder<ThemeModeHydratedValueCubit, ThemeMode>(
          builder: (context, themeMode) => MaterialApp.router(
            title: context.t.appName,
            theme: CustomTheme.lightTheme,
            darkTheme: CustomTheme.darkTheme,
            themeMode: themeMode,
            locale: TranslationProvider.of(context).flutterLocale,
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            routerConfig: GoRouterConfig.routes,
          ),
        ),
      );

  void _onLanguageOptionChanged(BuildContext _, LanguageOption option) =>
      LocaleSettings.setLocaleSync(switch (option) {
        .english => .en,
        .german => .de,
        .system => AppLocaleUtils.findDeviceLocale(),
      });
}
