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

      test('returns null for a missing key.', () {
        expect(LanguageOptionHydratedValueCubit().fromJson({}), isNull);
      });

      test('returns null for an unknown name.', () {
        final result = LanguageOptionHydratedValueCubit().fromJson({
          'option': 'klingon',
        });
        expect(result, isNull);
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

    test(
      'storagePrefix does not depend on the runtime type.',
      () => expect(
        _RenamedLanguageOptionCubit().storagePrefix,
        'LanguageOptionHydratedValueCubit',
      ),
    );
  });

  group('ThemeModeHydratedValueCubit', () {
    test(
      'initial state is ThemeMode.system.',
      () => expect(ThemeModeHydratedValueCubit().state, ThemeMode.system),
    );

    group('update', () {
      blocTest<ThemeModeHydratedValueCubit, ThemeMode>(
        'emits new state correctly.',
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

      test('returns null for a missing key.', () {
        expect(ThemeModeHydratedValueCubit().fromJson({}), isNull);
      });

      test('returns null for an unknown name.', () {
        final result = ThemeModeHydratedValueCubit().fromJson({
          'theme_mode': 'sepia',
        });
        expect(result, isNull);
      });
    });

    group('toJson', () {
      test('returns correctly.', () {
        final result = ThemeModeHydratedValueCubit().toJson(.system);
        expect(result, {'theme_mode': 'system'});
      });
    });

    test(
      'storagePrefix does not depend on the runtime type.',
      () => expect(
        _RenamedThemeModeCubit().storagePrefix,
        'ThemeModeHydratedValueCubit',
      ),
    );
  });
}

// Stand in for an obfuscated class name: a different runtime type.
class _RenamedLanguageOptionCubit() extends LanguageOptionHydratedValueCubit;

class _RenamedThemeModeCubit() extends ThemeModeHydratedValueCubit;
