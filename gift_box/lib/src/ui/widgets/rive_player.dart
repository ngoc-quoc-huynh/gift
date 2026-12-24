import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

class const RivePlayer({
  required final String asset,
  required final String artboardName,
  final void Function(StateMachine stateMachine)? onLoaded,
  final VoidCallback? onFailed,
  super.key,
}) extends StatefulWidget {
  @override
  State<RivePlayer> createState() => _RivePlayerState();
}

class _RivePlayerState() extends State<RivePlayer> {
  late final _fileLoader = FileLoader.fromAsset(
    widget.asset,
    riveFactory: .rive,
  );

  @override
  void dispose() {
    _fileLoader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RiveWidgetBuilder(
      artboardSelector: .byName(widget.artboardName),
      fileLoader: _fileLoader,
      onLoaded: (state) => widget.onLoaded?.call(state.controller.stateMachine),
      onFailed: (_, _) => widget.onFailed?.call(),
      builder: (context, state) => switch (state) {
        RiveLoaded() => RiveWidget(
          controller: state.controller,
        ),
        RiveLoading() || RiveFailed() => const SizedBox.shrink(),
      },
    );
  }
}
