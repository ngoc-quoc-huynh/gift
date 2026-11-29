import 'package:gift_keys/ui/blocs/language_option.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';

abstract class HydratedValueCubit<T>(super.state) extends HydratedCubit<T> {
  void update(T newState) => emit(newState);
}

class LanguageOptionHydratedValueCubit()
    extends HydratedValueCubit<LanguageOption> {
  this : super(.system);

  // Fixed, because the default runtimeType name changes under obfuscation.
  @override
  String get storagePrefix => 'LanguageOptionHydratedValueCubit';

  @override
  LanguageOption? fromJson(Map<String, dynamic> json) => switch (json) {
    {'option': final String name} => LanguageOption.values.asNameMap()[name],
    _ => null,
  };

  @override
  Map<String, dynamic> toJson(LanguageOption option) => {
    'option': option.name,
  };
}

class ThemeModeHydratedValueCubit() extends HydratedValueCubit<ThemeMode> {
  this : super(.system);

  // Fixed, because the default runtimeType name changes under obfuscation.
  @override
  String get storagePrefix => 'ThemeModeHydratedValueCubit';

  @override
  ThemeMode? fromJson(Map<String, dynamic> json) => switch (json) {
    {'theme_mode': final String name} => ThemeMode.values.asNameMap()[name],
    _ => null,
  };

  @override
  Map<String, dynamic> toJson(ThemeMode themeMode) => {
    'theme_mode': themeMode.name,
  };
}
