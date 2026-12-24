import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box/src/ui/blocs/countdown/countdown_cubit.dart';
import 'package:gift_box/src/ui/utils/countdown_colors.dart';
import 'package:gift_box/src/ui/utils/duration_extension.dart';
import 'package:gift_box/src/ui/widgets/countdown/animated_digits.dart';
import 'package:gift_box/src/ui/widgets/countdown/countdown_labels.dart';
import 'package:material_ui/material_ui.dart';

/// Shows the remaining time and turns into a button when the time is up.
class const Countdown({
  required final CountdownColors colors,
  required final CountdownLabels labels,
  required final VoidCallback onPressed,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<CountdownCubit, CountdownState>(
        builder: (context, state) => switch (state) {
          CountdownLoadInProgress() => const SizedBox.shrink(),
          CountdownRunning(:final remainingTime) => _CountdownPill(
            colors: colors,
            spokenTime: labels.describe(remainingTime),
            child: _CountdownTime(
              key: ValueKey((
                remainingTime.inDays > 0,
                remainingTime.inHours > 0,
              )),
              time: remainingTime,
              labels: labels,
              foreground: colors.foreground,
            ),
          ),
          CountdownFinished() => _CountdownPill(
            colors: colors,
            onPressed: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 96),
              child: Padding(
                padding: const .symmetric(horizontal: 48),
                child: Row(
                  mainAxisSize: .min,
                  spacing: 12,
                  children: [
                    const Icon(
                      Icons.card_giftcard,
                      size: 32,
                    ),
                    Text(labels.openGift),
                  ],
                ),
              ),
            ),
          ),
        },
      );
}

class const _CountdownTime({
  required final Duration time,
  required final CountdownLabels labels,
  required final Color foreground,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = TextTheme.of(context).apply(
      displayColor: foreground,
      bodyColor: foreground,
    );
    final days = time.inDays;
    final clockStyle = switch (time) {
      Duration(inDays: > 0) => theme.headlineSmall,
      Duration(inHours: > 0) => theme.displayMedium?.copyWith(
        fontWeight: .w300,
      ),
      _ => theme.displayLarge?.copyWith(fontWeight: .w300),
    };

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 80),
      child: Padding(
        padding: const .symmetric(
          horizontal: 34,
          vertical: 8,
        ),
        child: Row(
          mainAxisSize: .min,
          spacing: 20,
          children: [
            if (days > 0) ...[
              Row(
                mainAxisSize: .min,
                crossAxisAlignment: .baseline,
                textBaseline: .alphabetic,
                spacing: 7,
                children: [
                  AnimatedDigits(
                    '$days',
                    style: theme.displayMedium?.copyWith(fontWeight: .w300),
                  ),
                  Text(
                    labels.days(days),
                    style: theme.titleMedium,
                  ),
                ],
              ),
              SizedBox(
                width: 1,
                height: 32,
                child: ColoredBox(
                  color: foreground.withValues(alpha: 0.2),
                ),
              ),
            ],
            AnimatedDigits(
              time.toClock(),
              style: clockStyle,
            ),
          ],
        ),
      ),
    );
  }
}

class const _CountdownPill({
  required final CountdownColors colors,
  required final Widget child,
  final String? spokenTime,
  final VoidCallback? onPressed,
}) extends StatelessWidget {
  // Cubic approximation of the Material 3 expressive fast spatial spring.
  // https://m3.material.io/styles/motion/overview/specs#e3e4f10b-6314-47b7-9051-988066081fa0
  static const _expressiveFastSpatial = Cubic(0.42, 1.67, 0.21, 0.9);

  @override
  Widget build(BuildContext context) {
    final (:background, :foreground) = colors;
    return Semantics(
      container: true,
      label: spokenTime,
      excludeSemantics: spokenTime != null,
      child: IgnorePointer(
        ignoring: onPressed == null,
        child: FittedBox(
          fit: .scaleDown,
          child: FilledButtonTheme(
            data: const FilledButtonThemeData(variant: .material3Expressive),
            child: FilledButton(
              onPressed: onPressed,
              style: FilledButton.styleFrom(
                sizeVariant: .large,
                backgroundColor: background,
                disabledBackgroundColor: background,
                foregroundColor: foreground,
                disabledForegroundColor: foreground,
                side: BorderSide(color: foreground.withValues(alpha: 0.2)),
                // The content brings its own size, so that it can animate.
                padding: .zero,
                minimumSize: .zero,
              ),
              child: AnimatedSize(
                duration: Durations.medium3,
                curve: _expressiveFastSpatial,
                child: AnimatedSwitcher(
                  duration: Durations.medium3,
                  reverseDuration: Durations.short3,
                  switchInCurve: const Interval(0.4, 1),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
