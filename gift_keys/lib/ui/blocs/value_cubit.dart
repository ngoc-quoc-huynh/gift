import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/ui/blocs/language_option.dart';
import 'package:material_ui/material_ui.dart';

typedef DateTimeValueCubit = ValueCubit<DateTime?>;
typedef LanguageOptionValueCubit = ValueCubit<LanguageOption>;
typedef ThemeModeValueCubit = ValueCubit<ThemeMode>;

class ValueCubit<T>(super.initialState) extends Cubit<T> {
  void update(T newState) => emit(newState);
}
