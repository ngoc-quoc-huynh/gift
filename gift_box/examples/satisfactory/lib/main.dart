import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/language_option.dart';
import 'package:gift_box_satisfactory/ui/blocs/music_tape/music_tape_bloc.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/resources/theme.dart';
import 'package:gift_box_satisfactory/ui/router/go_router_config.dart';
import 'package:gift_box_satisfactory/ui/widgets/error_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Injector.setupLogger();
  _registerErrorHandlers(Injector.instance<LoggerRepository>());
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
    runApp(TranslationProvider(child: const StartupErrorApp()));
    return;
  }
  runApp(TranslationProvider(child: const App()));
}

void _registerErrorHandlers(LoggerRepository loggerRepository) {
  FlutterError.onError = (details) => loggerRepository.logError(
    'Uncaught Flutter error.',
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

/// Shown when startup fails, before any dependency is available.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: context.t.appName,
      theme: CustomTheme.light,
      darkTheme: CustomTheme.dark,
      locale: TranslationProvider.of(context).flutterLocale,
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(body: ErrorText(text: context.t.general.error)),
    );
  }
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HydratedBoolCubit>(
      create: (_) => HydratedBoolCubit(
        initialState: false,
        storageKey: 'has_opened_gift',
      ),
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
  late final _routerConfig = GoRouterConfig.build(
    hasOpenedGift: context.read<HydratedBoolCubit>().state,
  );

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<HydratedLanguageOptionCubit>(
          create: (_) => HydratedLanguageOptionCubit(
            initialState: LanguageOption.english,
            storageKey: 'locale',
            values: LanguageOption.values,
          ),
        ),
        BlocProvider<HydratedThemeModeCubit>(
          create: (_) => HydratedThemeModeCubit(
            initialState: ThemeMode.light,
            storageKey: 'theme_mode',
            values: ThemeMode.values,
          ),
        ),
        BlocProvider<MusicTapeBloc>(
          create: (_) =>
              Injector.instance<MusicTapeBloc>()
                ..add(const MusicTapeInitializeEvent()),
          lazy: false,
        ),
      ],
      child: _LocaleListener(
        child: BlocBuilder<HydratedThemeModeCubit, ThemeMode>(
          builder: (context, themeMode) => MaterialApp.router(
            title: context.t.appName,
            theme: CustomTheme.light,
            darkTheme: CustomTheme.dark,
            themeMode: themeMode,
            locale: TranslationProvider.of(context).flutterLocale,
            supportedLocales: AppLocaleUtils.supportedLocales,
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            routerConfig: _routerConfig,
          ),
        ),
      ),
    );
  }
}

/// Applies the language preference and follows device locale changes.
class _LocaleListener extends StatefulWidget {
  const _LocaleListener({required this.child});

  final Widget child;

  @override
  State<_LocaleListener> createState() => _LocaleListenerState();
}

class _LocaleListenerState extends State<_LocaleListener>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _applyPreference(
      context,
      context.read<HydratedLanguageOptionCubit>().state,
    );
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    super.didChangeLocales(locales);
    _applyPreference(
      context,
      context.read<HydratedLanguageOptionCubit>().state,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HydratedLanguageOptionCubit, LanguageOption>(
      listener: _applyPreference,
      child: widget.child,
    );
  }

  void _applyPreference(
    BuildContext _,
    LanguageOption preference,
  ) => LocaleSettings.setLocaleSync(switch (preference) {
    LanguageOption.german => AppLocale.de,
    LanguageOption.english => AppLocale.en,
    LanguageOption.system => AppLocaleUtils.findDeviceLocale(),
  });
}
