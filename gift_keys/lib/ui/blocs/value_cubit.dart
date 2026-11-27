import 'package:file/file.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/domain/models/language.dart';
import 'package:material_ui/material_ui.dart';

typedef DateTimeValueCubit = ValueCubit<DateTime?>;
typedef FileValueCubit = ValueCubit<File?>;
typedef LanguageOptionValueCubit = ValueCubit<LanguageOption>;
typedef ThemeModeValueCubit = ValueCubit<ThemeMode>;

class ValueCubit<T> extends Cubit<T> {
  ValueCubit(super.initialState);

  void update(T newState) => emit(newState);
}
