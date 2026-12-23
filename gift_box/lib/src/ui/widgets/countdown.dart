import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/src/ui/blocs/countdown/countdown_cubit.dart';
import 'package:gift_box/src/ui/utils/duration_extension.dart';
import 'package:gift_box/src/ui/widgets/frosted_background.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the remaining time of the [CountdownCubit] above it and, once the time
/// is up, a button.
class const Countdown({
  required final String label,
  required final VoidCallback onPressed,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final textStyle = TextTheme.of(
      context,
    ).displayLarge?.copyWith(color: ColorScheme.of(context).surface);

    return BlocBuilder<CountdownCubit, CountdownState>(
      builder: (context, state) => switch (state) {
        CountdownLoadInProgress() => const SizedBox.shrink(),
        CountdownRunning(:final remainingTime) => FrostedBackground(
          child: FittedBox(
            fit: .scaleDown,
            child: Text(
              remainingTime.toDDHHMMSS(),
              style: textStyle?.copyWith(letterSpacing: 1.5),
            ),
          ),
        ),
        CountdownFinished() => FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(.circular(16)),
            ),
            padding: EdgeInsets.zero,
          ),
          onPressed: onPressed,
          child: FrostedBackground(
            child: Text(label, style: textStyle),
          ),
        ),
      },
    );
  }
}
