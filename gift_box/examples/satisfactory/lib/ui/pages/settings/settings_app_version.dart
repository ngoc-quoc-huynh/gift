import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/app_version/app_version_cubit.dart';
import 'package:material_ui/material_ui.dart';

class SettingsAppVersion extends StatelessWidget {
  const SettingsAppVersion({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppVersionCubit>(
      create: (_) => Injector.instance<AppVersionCubit>(),
      child: Builder(
        builder: (context) => SafeArea(
          minimum: const EdgeInsets.only(bottom: 20),
          child: SizedBox(
            height: kBottomNavigationBarHeight,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Text(context.read<AppVersionCubit>().state),
            ),
          ),
        ),
      ),
    );
  }
}
