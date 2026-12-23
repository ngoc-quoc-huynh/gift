import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box/ui.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/resources/config.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

class const TimerCountdown({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<CountdownCubit>(
      create: (_) =>
          Injector.instance<CountdownCubit>()
            ..watch(Config.birthday).unawaited(),
      child: Countdown(
        label: context.t.pages.timer.tapMe,
        onPressed: () => context.goRoute(.gift),
      ),
    );
  }
}
