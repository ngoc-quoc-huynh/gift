import 'package:gift_box_satisfactory/ui/blocs/language_option.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';

final class HydratedValueCubit<T extends Enum>({
  required T initialState,
  required final String storageKey,
  required final List<T> values,
}) extends HydratedCubit<T> {
  this : super(initialState);

  // A fixed prefix, because --obfuscate renames the runtime type between
  // builds. The key keeps cubits of the same type apart.
  @override
  String get storagePrefix => 'hydrated_value.';

  @override
  String get id => storageKey;

  void update(T newState) => emit(newState);

  @override
  T fromJson(Map<String, dynamic> json) =>
      values.byName(json[storageKey] as String);

  @override
  Map<String, dynamic>? toJson(T state) => {storageKey: state.name};
}

typedef HydratedThemeModeCubit = HydratedValueCubit<ThemeMode>;
typedef HydratedLanguageOptionCubit = HydratedValueCubit<LanguageOption>;
