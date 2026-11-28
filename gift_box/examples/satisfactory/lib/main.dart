import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/models/locale.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/static/resources/theme.dart';
import 'package:gift_box_satisfactory/ui/blocs/app_bloc_observer.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/music_tape_bloc.dart';
import 'package:gift_box_satisfactory/ui/router/config.dart';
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
  Bloc.observer = AppBlocObserver(loggerRepository);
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
        BlocProvider<HydratedTranslationLocalePreferenceCubit>(
          create: (_) => HydratedTranslationLocalePreferenceCubit(
            initialState: TranslationLocalePreference.english,
            storageKey: 'locale',
            values: TranslationLocalePreference.values,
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
      context.read<HydratedTranslationLocalePreferenceCubit>().state,
    );
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    super.didChangeLocales(locales);
    _applyPreference(
      context,
      context.read<HydratedTranslationLocalePreferenceCubit>().state,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<
      HydratedTranslationLocalePreferenceCubit,
      TranslationLocalePreference
    >(listener: _applyPreference, child: widget.child);
  }

  void _applyPreference(
    BuildContext _,
    TranslationLocalePreference preference,
  ) => LocaleSettings.setLocaleSync(switch (preference) {
    TranslationLocalePreference.german => AppLocale.de,
    TranslationLocalePreference.english => AppLocale.en,
    TranslationLocalePreference.system => AppLocaleUtils.findDeviceLocale(),
  });
}
