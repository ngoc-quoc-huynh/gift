import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box/ui.dart';
import 'package:gift_box_basic/injector.dart';
import 'package:gift_box_basic/ui/pages/gift/gift_page.dart';
import 'package:gift_box_basic/ui/resources/config.dart';
import 'package:material_ui/material_ui.dart';

class const TimerPage({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MultiBlocProvider(
        providers: [
          BlocProvider<ImagesCubit>(
            create: (_) => Injector.instance<ImagesCubit>()..load().unawaited(),
          ),
          BlocProvider<CountdownCubit>(
            create: (_) =>
                Injector.instance<CountdownCubit>()
                  ..watch(Config.countdownEnd).unawaited(),
          ),
        ],
        child: PhotoCountdown(
          labels: CountdownLabels(
            openGift: 'See your gift',
            lessThanAMinute: 'Less than a minute',
            days: (count) => count == 1 ? 'day' : 'days',
            hours: (count) => count == 1 ? 'hour' : 'hours',
            minutes: (count) => count == 1 ? 'minute' : 'minutes',
          ),
          onPressed: () => _openGiftPage(context),
        ),
      ),
    );
  }

  void _openGiftPage(BuildContext context) => Navigator.pushReplacement(
    context,
    MaterialPageRoute<void>(builder: (_) => const GiftPage()),
  ).unawaited();
}
