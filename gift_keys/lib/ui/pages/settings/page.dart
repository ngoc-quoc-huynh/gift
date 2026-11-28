import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_keys/ui/blocs/key_metas/key_metas_cubit.dart';
import 'package:gift_keys/ui/blocs/language_option.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/settings/app_version.dart';
import 'package:gift_keys/ui/pages/settings/card.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/cache.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/design.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/feedback.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/language.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/reset.dart';
import 'package:gift_keys/ui/pages/settings/item.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/router/routes.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:gift_keys/ui/widgets/responsive_box.dart';
import 'package:gift_keys/ui/widgets/snack_bar.dart';
import 'package:material_ui/material_ui.dart';

class const SettingsPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final translations = context.t.pages.settings;
    return Scaffold(
      appBar: AppBar(title: Text(translations.appBar)),
      bottomNavigationBar: const SettingsAppVersion(),
      body: BlocListener<SettingsCubit, SettingsState>(
        listener: _onSettingsStateChanged,
        child: Center(
          child: ResponsiveBox(
            child: ListView(
              padding: const .symmetric(
                horizontal: Sizes.horizontalPadding,
                vertical: Sizes.verticalPadding,
              ),
              children: [
                SettingsCard(
                  children: [
                    BlocListener<ThemeModeHydratedValueCubit, ThemeMode>(
                      listener: _onThemeModeChanged,
                      child: SettingsItem(
                        icon: Icons.brightness_6_rounded,
                        title: translations.design,
                        onTap: () => unawaited(
                          SettingsDesignDialog.show(
                            context,
                            context.read<ThemeModeHydratedValueCubit>().state,
                          ),
                        ),
                      ),
                    ),
                    BlocListener<
                      LanguageOptionHydratedValueCubit,
                      LanguageOption
                    >(
                      listener: _onLanguageOptionChanged,
                      child: SettingsItem(
                        icon: Icons.flag_outlined,
                        title: translations.language,
                        onTap: () => unawaited(
                          SettingsLanguageDialog.show(
                            context,
                            context
                                .read<LanguageOptionHydratedValueCubit>()
                                .state,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SettingsCard(
                  children: [
                    SettingsItem(
                      icon: Icons.cached_outlined,
                      title: translations.cache,
                      onTap: () => unawaited(SettingsCacheDialog.show(context)),
                    ),
                    BlocListener<KeyMetasCubit, KeyMetasState>(
                      listener: _onKeysStateChanged,
                      child: SettingsItem(
                        icon: Icons.restart_alt,
                        title: translations.reset,
                        onTap: () =>
                            unawaited(SettingsResetDialog.show(context)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SettingsCard(
                  children: [
                    SettingsItem(
                      icon: Icons.feedback_outlined,
                      title: translations.feedback,
                      onTap: () =>
                          unawaited(SettingsFeedbackDialog.show(context)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SettingsCard(
                  children: [
                    SettingsItem(
                      icon: Icons.library_books_outlined,
                      title: translations.license,
                      onTap: () => context.pushRoute(Routes.licensePage),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Waits a frame so the snack bar uses the new locale.
  void _onLanguageOptionChanged(BuildContext context, _) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          CustomSnackBar.showSuccess(
            context,
            context.t.pages.settings.languageUpdate,
          );
        }
      });

  void _onThemeModeChanged(BuildContext context, _) =>
      CustomSnackBar.showSuccess(
        context,
        context.t.pages.settings.designUpdate,
      );

  void _onKeysStateChanged(BuildContext context, KeyMetasState state) =>
      switch (state) {
        KeyMetasResetOnSuccess() => CustomSnackBar.showSuccess(
          context,
          context.t.pages.settings.resetUpdate,
        ),
        KeyMetasResetOnFailure() => CustomSnackBar.showError(
          context,
          context.t.general.error,
        ),
        _ => null,
      };

  void _onSettingsStateChanged(BuildContext context, SettingsState state) =>
      switch (state) {
        SettingsInitial() => null,
        SettingsCacheOnSuccess() => CustomSnackBar.showSuccess(
          context,
          context.t.pages.settings.cacheUpdate,
        ),
        SettingsCacheOnFailure() ||
        SettingsFeedbackOnFailure() => CustomSnackBar.showError(
          context,
          context.t.general.error,
        ),
      };
}
