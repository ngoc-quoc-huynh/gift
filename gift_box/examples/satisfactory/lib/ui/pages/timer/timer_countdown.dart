import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:gift_box_satisfactory/ui/blocs/countdown/countdown_cubit.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/pages/timer/frosted_background.dart';
import 'package:gift_box_satisfactory/ui/resources/config.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:gift_box_satisfactory/ui/utils/duration_extension.dart';
import 'package:material_ui/material_ui.dart';

class const TimerCountdown({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final textStyle = context.textTheme.displayLarge?.copyWith(
      color: theme.colorScheme.surface,
    );

    return BlocProvider<CountdownCubit>(
      create: (_) {
        final cubit = Injector.instance<CountdownCubit>();
        unawaited(cubit.watch(Config.birthday));

        return cubit;
      },
      child: BlocBuilder<CountdownCubit, CountdownState>(
        builder: (context, state) => switch (state) {
          CountdownLoadInProgress() => const SizedBox.shrink(),
          CountdownRunning(:final remainingTime) => FrostedBackground(
            child: Text(
              remainingTime.toDDHHMMSS(),
              style: textStyle?.copyWith(letterSpacing: 1.5),
            ),
          ),
          CountdownFinished() => const _Button(),
        },
      ),
    );
  }
}

class const _Button() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final textStyle = theme.textTheme.displayLarge?.copyWith(
      color: theme.colorScheme.surface,
    );

    return FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(.circular(16)),
        ),
        padding: EdgeInsets.zero,
      ),
      onPressed: () => context.goRoute(.gift),
      child: FrostedBackground(
        child: Text(
          context.t.pages.timer.tapMe,
          style: textStyle,
        ),
      ),
    );
  }
}
