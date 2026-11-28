import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/models/locale.dart';
import 'package:material_ui/material_ui.dart';

base class ValueCubit<T> extends Cubit<T> {
  ValueCubit(super.initialState);

  @mustCallSuper
  void update(T newState) => emit(newState);
}

typedef BoolCubit = ValueCubit<bool>;
typedef DoubleCubit = ValueCubit<double>;
typedef ThemeModeCubit = ValueCubit<ThemeMode>;
typedef TranslationLocalePreferenceCubit =
    ValueCubit<TranslationLocalePreference>;

final class WelcomeOverlayCubit extends BoolCubit {
  WelcomeOverlayCubit(super.initialState);
}
