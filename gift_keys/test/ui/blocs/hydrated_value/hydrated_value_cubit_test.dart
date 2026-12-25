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

  tearDownAll(() => HydratedBloc.storage = null);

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
        'emits the new value.',
        build: LanguageOptionHydratedValueCubit.new,
        act: (cubit) => cubit.update(.english),
        expect: () => [LanguageOption.english],
      );
    });

    group('fromJson', () {
      test('restores the value that toJson stores.', () {
        final cubit = LanguageOptionHydratedValueCubit();

        final json = cubit.toJson(.english);

        expect(json, {'option': 'english'});
        expect(cubit.fromJson(json), LanguageOption.english);
      });

      test('returns null for a missing key.', () {
        expect(LanguageOptionHydratedValueCubit().fromJson({}), isNull);
      });

      test('returns null for an unknown name.', () {
        expect(
          LanguageOptionHydratedValueCubit().fromJson({'option': 'klingon'}),
          isNull,
        );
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
        'emits the new value.',
        build: ThemeModeHydratedValueCubit.new,
        act: (cubit) => cubit.update(.dark),
        expect: () => [ThemeMode.dark],
      );
    });

    group('fromJson', () {
      test('restores the value that toJson stores.', () {
        final cubit = ThemeModeHydratedValueCubit();

        final json = cubit.toJson(.dark);

        expect(json, {'theme_mode': 'dark'});
        expect(cubit.fromJson(json), ThemeMode.dark);
      });

      test('returns null for a missing key.', () {
        expect(ThemeModeHydratedValueCubit().fromJson({}), isNull);
      });

      test('returns null for an unknown name.', () {
        expect(
          ThemeModeHydratedValueCubit().fromJson({'theme_mode': 'sepia'}),
          isNull,
        );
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
