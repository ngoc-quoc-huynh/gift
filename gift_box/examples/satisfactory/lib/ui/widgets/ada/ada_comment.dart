import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gift_box_satisfactory/ui/blocs/ada_audio/ada_audio_bloc.dart';
import 'package:gift_box_satisfactory/ui/i18n/translations.g.dart';
import 'package:gift_box_satisfactory/ui/resources/sizes.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:gift_box_satisfactory/ui/utils/shop_item_id_extension.dart';
import 'package:material_ui/material_ui.dart';

class AdaComment extends StatelessWidget {
  const AdaComment({
    required this.isAnimationComplete,
    required this.onHeightChanged,
    super.key,
  });

  final bool isAnimationComplete;
  final ValueChanged<double> onHeightChanged;

  static const _startOpacity = 0.0;
  static const _endOpacity = 1.0;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: switch (isAnimationComplete) {
        false => _startOpacity,
        true => _endOpacity,
      },
      curve: Sizes.adaAnimationCurve,
      duration: Sizes.adaAnimationDuration,
      child: BlocBuilder<AdaAudioBloc, AdaAudioState>(
        builder: (context, state) => switch (state) {
          AdaAudioPlaying(:final id, :final segment) => _Body(
            id.comment(context.t, segment),
            onHeightChanged,
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }
}

class _Body extends StatefulWidget {
  const _Body(this.text, this.onHeightChanged);

  final String text;
  final ValueChanged<double> onHeightChanged;

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  final _key = GlobalKey();

  @override
  void initState() {
    super.initState();
    _updateWidgetSize();
  }

  @override
  void didUpdateWidget(covariant _Body oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _updateWidgetSize();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colorScheme = theme.colorScheme;

    return SizedBox(
      key: _key,
      child: Material(
        child: ColoredBox(
          color: Colors.black
              .harmonizeWith(colorScheme.primary)
              .withValues(alpha: 0.8),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              widget.text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: switch (theme.brightness) {
                  Brightness.dark => colorScheme.inverseSurface,
                  Brightness.light => colorScheme.surface,
                }.harmonizeWith(colorScheme.primary),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _updateWidgetSize() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final renderBox = _key.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      widget.onHeightChanged(renderBox.size.height);
    }
  });
}
