import 'package:gift_box_satisfactory/domain/models/locale.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';

base class HydratedValueCubit<T> extends HydratedCubit<T> {
  HydratedValueCubit({
    required T initialState,
    required this.storageKey,
  }) : super(initialState);

  final String storageKey;

  // A fixed prefix, because --obfuscate renames the runtime type between
  // builds. The key keeps cubits of the same type apart.
  @override
  String get storagePrefix => 'hydrated_value.';

  @override
  String get id => storageKey;

  @mustCallSuper
  void update(T newState) => emit(newState);

  @override
  T fromJson(Map<String, dynamic> json) => json[storageKey] as T;

  @override
  Map<String, dynamic>? toJson(T state) => {storageKey: state};
}

typedef HydratedBoolCubit = HydratedValueCubit<bool>;
typedef HydratedIntCubit = HydratedValueCubit<int>;

final class HydratedEnumCubit<T extends Enum> extends HydratedValueCubit<T> {
  HydratedEnumCubit({
    required super.initialState,
    required super.storageKey,
    required this.values,
  });

  final List<T> values;

  @override
  T fromJson(Map<String, dynamic> json) =>
      values.byName(json[storageKey] as String);

  @override
  Map<String, dynamic>? toJson(T state) => {storageKey: state.name};
}

typedef HydratedThemeModeCubit = HydratedEnumCubit<ThemeMode>;
typedef HydratedTranslationLocalePreferenceCubit =
    HydratedEnumCubit<TranslationLocalePreference>;
