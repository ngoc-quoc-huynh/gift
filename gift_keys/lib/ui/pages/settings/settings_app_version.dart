import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/app_version/app_version_cubit.dart';
import 'package:gift_keys/ui/resources/sizes.dart';
import 'package:material_ui/material_ui.dart';

class const SettingsAppVersion({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<AppVersionCubit>(
      create: (_) => Injector.instance<AppVersionCubit>(),
      child: Builder(
        builder: (context) => SafeArea(
          minimum: const .only(bottom: Sizes.verticalPadding),
          child: Text(
            context.read<AppVersionCubit>().state,
            textAlign: .center,
          ),
        ),
      ),
    );
  }
}
