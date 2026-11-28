import 'package:gift_keys/ui/blocs/language_option.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';

abstract class HydratedValueCubit<T>(super.state) extends HydratedCubit<T> {
  void update(T newState) => emit(newState);
}

class LanguageOptionHydratedValueCubit()
    extends HydratedValueCubit<LanguageOption> {
  this : super(.system);

  @override
  LanguageOption? fromJson(Map<String, dynamic> json) =>
      LanguageOption.values.byName(json['option'] as String);

  @override
  Map<String, dynamic>? toJson(LanguageOption option) => {
    'option': option.name,
  };
}

class ThemeModeHydratedValueCubit() extends HydratedValueCubit<ThemeMode> {
  this : super(.system);

  @override
  ThemeMode? fromJson(Map<String, dynamic> json) =>
      ThemeMode.values.byName(json['theme_mode'] as String);

  @override
  Map<String, dynamic>? toJson(ThemeMode themeMode) => {
    'theme_mode': themeMode.name,
  };
}
