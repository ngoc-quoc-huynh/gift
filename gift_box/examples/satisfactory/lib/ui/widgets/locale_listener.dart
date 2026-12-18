import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/hydrated_value/hydrated_value_cubit.dart';
import 'package:gift_box_satisfactory/ui/blocs/language_option.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:material_ui/material_ui.dart';

/// Applies the language preference, also the saved one at the start.
class const LocaleListener({required final Widget child, super.key})
    extends StatefulWidget {
  @override
  State<LocaleListener> createState() => _LocaleListenerState();
}

class _LocaleListenerState() extends State<LocaleListener> {
  @override
  void initState() {
    super.initState();
    _applyPreference(
      context,
      context.read<HydratedLanguageOptionCubit>().state,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HydratedLanguageOptionCubit, LanguageOption>(
      listener: _applyPreference,
      child: widget.child,
    );
  }

  void _applyPreference(
    BuildContext _,
    LanguageOption preference,
  ) => switch (preference) {
    .german => LocaleSettings.setLocaleSync(AppLocale.de),
    .english => LocaleSettings.setLocaleSync(AppLocale.en),
    .system => LocaleSettings.useDeviceLocaleSync(),
  };
}
