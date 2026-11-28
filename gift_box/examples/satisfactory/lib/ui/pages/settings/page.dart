import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/domain/models/locale.dart';
import 'package:gift_box_satisfactory/domain/models/shop_item_id.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/static/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/static/resources/sizes.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/music_tape_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/purchased_items_cubit.dart';
import 'package:gift_box_satisfactory/ui/pages/settings/app_version.dart';
import 'package:gift_box_satisfactory/ui/pages/settings/dialogs/design.dart';
import 'package:gift_box_satisfactory/ui/pages/settings/dialogs/feedback.dart';
import 'package:gift_box_satisfactory/ui/pages/settings/dialogs/language.dart';
import 'package:gift_box_satisfactory/ui/pages/settings/item.dart';
import 'package:gift_box_satisfactory/ui/pages/settings/section.dart';
import 'package:gift_box_satisfactory/ui/router/route.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:gift_box_satisfactory/ui/widgets/error_text.dart';
import 'package:gift_box_satisfactory/ui/widgets/loading_indicator.dart';
import 'package:gift_box_satisfactory/ui/widgets/max_width_box.dart';
import 'package:material_ui/material_ui.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t.pages.settings.appBar),
      ),
      bottomNavigationBar: const SettingsAppVersion(),
      body: MaxWidthBox(
        child: BlocProvider<PurchasedItemsCubit>(
          create: (_) {
            final cubit = Injector.instance<PurchasedItemsCubit>();
            unawaited(cubit.watch());

            return cubit;
          },
          child: BlocBuilder<PurchasedItemsCubit, PurchasedItemsState>(
            builder: (context, state) => switch (state) {
              PurchasedItemsLoadInProgress() => const LoadingIndicator(),
              PurchasedItemsLoadOnSuccess(:final ids) => _Body(ids),
              PurchasedItemsLoadOnFailure() => ErrorText(
                text: context.t.general.error,
              ),
            },
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.ids);

  final Set<ShopItemId> ids;

  @override
  Widget build(BuildContext context) {
    final translations = context.t.pages.settings;
    final isDesignModeUnlocked = ids.contains(ShopItemId.darkMode);
    final isLanguageUnlocked = ids.contains(ShopItemId.germanDrive);
    final isMusicModeUnlocked = ids.contains(ShopItemId.musicTape);

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: Sizes.horizontalPadding,
        vertical: Sizes.verticalPadding,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: SettingsSection(
            title: translations.section1,
            items: [
              BlocBuilder<HydratedThemeModeCubit, ThemeMode>(
                builder: (context, themeMode) => SettingsItem(
                  icon: Icons.palette_outlined,
                  iconColor: Colors.deepOrange,
                  title: translations.design.label,
                  subtitle: switch (themeMode) {
                    ThemeMode.dark => translations.design.dark,
                    ThemeMode.light => translations.design.light,
                    ThemeMode.system => translations.design.system,
                  },
                  onPressed: () => SettingsDesignDialog.show(context),
                  enabled: isDesignModeUnlocked,
                ),
              ),
              BlocBuilder<
                HydratedTranslationLocalePreferenceCubit,
                TranslationLocalePreference
              >(
                builder: (context, locale) => SettingsItem(
                  icon: Icons.language_outlined,
                  iconColor: Colors.blue,
                  title: translations.language.label,
                  subtitle: switch (locale) {
                    TranslationLocalePreference.english =>
                      translations.language.english,
                    TranslationLocalePreference.german =>
                      translations.language.german,
                    TranslationLocalePreference.system =>
                      translations.language.system,
                  },
                  onPressed: () => SettingsLanguageDialog.show(context),
                  enabled: isLanguageUnlocked,
                ),
              ),
              BlocBuilder<MusicTapeBloc, bool>(
                builder: (context, isEnabled) => SettingsItem(
                  icon: Icons.music_note_outlined,
                  iconColor: Colors.green,
                  title: translations.music.label,
                  subtitle: switch (isEnabled) {
                    false => translations.music.disabled,
                    true => translations.music.enabled,
                  },
                  enabled: isMusicModeUnlocked,
                  trailing: Switch(
                    value: isEnabled,
                    onChanged: switch (isMusicModeUnlocked) {
                      false => null,
                      true => (isEnabled) => _onMusicSwitchChanged(
                        context,
                        isEnabled,
                      ),
                    },
                  ),
                ),
              ),
            ],
          ),
        ),

        SettingsSection(
          title: translations.section2,
          items: [
            SettingsItem(
              icon: Icons.feedback_outlined,
              iconColor: Colors.orange,
              title: translations.feedback.label,
              subtitle: translations.feedback.subtitle,
              onPressed: () => SettingsFeedbackDialog.show(context),
            ),
            SettingsItem(
              icon: Icons.description_outlined,
              iconColor: Colors.grey,
              title: translations.license.label,
              onPressed: () => context.pushRoute(AppRoute.license),
            ),
          ],
        ),
      ],
    );
  }

  void _onMusicSwitchChanged(BuildContext context, bool isEnabled) =>
      context.read<MusicTapeBloc>().add(
        switch (isEnabled) {
          false => const MusicTapeStopEvent(),
          true => const MusicTapePlayEvent(),
        },
      );
}
