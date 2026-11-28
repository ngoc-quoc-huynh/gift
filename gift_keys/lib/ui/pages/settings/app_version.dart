import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:material_ui/material_ui.dart';

class const SettingsAppVersion({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: kBottomNavigationBarHeight,
      child: SafeArea(
        minimum: const .only(bottom: Sizes.verticalPadding),
        child: Align(
          alignment: .bottomCenter,
          child: Text(context.read<SettingsCubit>().state.version),
        ),
      ),
    );
  }
}
