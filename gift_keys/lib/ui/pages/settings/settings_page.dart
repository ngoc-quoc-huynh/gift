import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/app_version/app_version_cubit.dart';
import 'package:gift_keys/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_keys/ui/blocs/language_option.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_cache_dialog.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_design_dialog.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_feedback_dialog.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_language_dialog.dart';
import 'package:gift_keys/ui/pages/settings/dialogs/settings_reset_dialog.dart';
import 'package:gift_keys/ui/pages/settings/settings_app_version.dart';
import 'package:gift_keys/ui/pages/settings/settings_card.dart';
import 'package:gift_keys/ui/pages/settings/settings_item.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:gift_keys/ui/utils/build_context_extension.dart';
import 'package:gift_keys/ui/widgets/responsive_box.dart';
import 'package:gift_keys/ui/widgets/snack_bar.dart';
import 'package:material_ui/material_ui.dart';

class const SettingsPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AppVersionCubit>(
          create: (_) => Injector.instance<AppVersionCubit>(),
        ),
        BlocProvider<SettingsCubit>(
          create: (_) => Injector.instance<SettingsCubit>(),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<SettingsCubit, SettingsState>(
            listener: _onSettingsStateChanged,
          ),
          BlocListener<ThemeModeHydratedValueCubit, ThemeMode>(
            listener: _onThemeModeChanged,
          ),
          BlocListener<LanguageOptionHydratedValueCubit, LanguageOption>(
            listener: _onLanguageOptionChanged,
          ),
        ],
        child: const _SettingsView(),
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

  void _onSettingsStateChanged(BuildContext context, SettingsState state) {
    switch (state) {
      case SettingsInitial():
        break;
      case SettingsCacheOnSuccess():
        // Drops decoded images whose files were just deleted.
        imageCache.clear();
        CustomSnackBar.showSuccess(
          context,
          context.t.pages.settings.cacheUpdate,
        );
      case SettingsResetOnSuccess():
        imageCache.clear();
        CustomSnackBar.showSuccess(
          context,
          context.t.pages.settings.resetUpdate,
        );
      case SettingsCacheOnFailure() ||
          SettingsFeedbackOnFailure() ||
          SettingsResetOnFailure():
        CustomSnackBar.showError(context, context.t.general.error);
    }
  }
}

class const _SettingsView() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final translations = context.t.pages.settings;
    return Scaffold(
      appBar: AppBar(title: Text(translations.appBar)),
      bottomNavigationBar: const SettingsAppVersion(),
      body: Center(
        child: ResponsiveBox(
          child: ListView(
            padding: const .symmetric(
              horizontal: Sizes.horizontalPadding,
              vertical: Sizes.verticalPadding,
            ),
            children: [
              SettingsCard(
                children: [
                  SettingsItem(
                    icon: Icons.brightness_6_rounded,
                    title: translations.design,
                    onTap: () => unawaited(
                      SettingsDesignDialog.show(
                        context,
                        context.read<ThemeModeHydratedValueCubit>().state,
                      ),
                    ),
                  ),
                  SettingsItem(
                    icon: Icons.flag_outlined,
                    title: translations.language,
                    onTap: () => unawaited(
                      SettingsLanguageDialog.show(
                        context,
                        context.read<LanguageOptionHydratedValueCubit>().state,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Sizes.cardSpacing),
              SettingsCard(
                children: [
                  SettingsItem(
                    icon: Icons.cached_outlined,
                    title: translations.cache,
                    onTap: () => unawaited(SettingsCacheDialog.show(context)),
                  ),
                  SettingsItem(
                    icon: Icons.restart_alt,
                    title: translations.reset,
                    onTap: () => unawaited(SettingsResetDialog.show(context)),
                  ),
                ],
              ),
              const SizedBox(height: Sizes.cardSpacing),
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
              const SizedBox(height: Sizes.cardSpacing),
              SettingsCard(
                children: [
                  SettingsItem(
                    icon: Icons.library_books_outlined,
                    title: translations.license,
                    onTap: () => context.pushRoute(.licensePage),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
