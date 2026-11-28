import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_keys/ui/blocs/language_option.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final storage = MockStorage();

  setUpAll(() {
    when(
      // ignore: avoid-dynamic, since it is the method signature.
      () => storage.write(any(), any<dynamic>()),
    ).thenAnswer((_) => Future.value());
    HydratedBloc.storage = storage;
  });

  group('LanguageOptionHydratedValueCubit', () {
    test(
      'initial state is LanguageOption.system.',
      () => expect(
        LanguageOptionHydratedValueCubit().state,
        LanguageOption.system,
      ),
    );

    group('update', () {
      blocTest<LanguageOptionHydratedValueCubit, LanguageOption>(
        'emits new state correctly.',
        build: LanguageOptionHydratedValueCubit.new,
        act: (cubit) => cubit.update(.english),
        expect: () => [LanguageOption.english],
      );
    });

    group('fromJson', () {
      test('returns correctly.', () {
        final result = LanguageOptionHydratedValueCubit().fromJson({
          'option': 'english',
        });
        expect(result, LanguageOption.english);
      });
    });

    group('toJson', () {
      test('returns correctly.', () {
        final result = LanguageOptionHydratedValueCubit().toJson(
          .system,
        );
        expect(result, {'option': 'system'});
      });
    });
  });

  group('ThemeModeHydratedValueCubit', () {
    test(
      'initial state is ThemeMode.system.',
      () => expect(ThemeModeHydratedValueCubit().state, ThemeMode.system),
    );

    group('update', () {
      blocTest<ThemeModeHydratedValueCubit, ThemeMode>(
        'emits new state correctly..',
        build: ThemeModeHydratedValueCubit.new,
        act: (cubit) => cubit.update(.dark),
        expect: () => [ThemeMode.dark],
      );
    });

    group('fromJson', () {
      test('returns correctly.', () {
        final result = ThemeModeHydratedValueCubit().fromJson({
          'theme_mode': 'dark',
        });
        expect(result, ThemeMode.dark);
      });
    });

    group('toJson', () {
      test('returns correctly.', () {
        final result = ThemeModeHydratedValueCubit().toJson(.system);
        expect(result, {'theme_mode': 'system'});
      });
    });
  });
}
