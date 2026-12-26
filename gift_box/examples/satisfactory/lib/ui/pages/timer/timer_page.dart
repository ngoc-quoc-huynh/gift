import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box/ui.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/resources/config.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';

class const TimerPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final timer = context.t.pages.timer;
    return Scaffold(
      body: MultiBlocProvider(
        providers: [
          BlocProvider<ImagesCubit>(
            create: (_) => Injector.instance<ImagesCubit>()..load().unawaited(),
          ),
          BlocProvider<CountdownCubit>(
            create: (_) =>
                Injector.instance<CountdownCubit>()
                  ..watch(Config.birthday).unawaited(),
          ),
        ],
        child: PhotoCountdown(
          labels: CountdownLabels(
            openGift: timer.openGift,
            lessThanAMinute: timer.lessThanAMinute,
            days: (count) => timer.days(n: count),
            hours: (count) => timer.hours(n: count),
            minutes: (count) => timer.minutes(n: count),
          ),
          onPressed: (photo) => context.goRoute(.gift, extra: photo),
        ),
      ),
    );
  }
}
