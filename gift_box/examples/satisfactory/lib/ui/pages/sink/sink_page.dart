import 'package:flutter/services.dart';
import 'package:gift_box/ui.dart';
import 'package:gift_box_satisfactory/ui/resources/assets.dart';
import 'package:gift_box_satisfactory/ui/resources/colors.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

class const SinkPage({super.key}) extends StatefulWidget {
  @override
  State<SinkPage> createState() => _SinkPageState();
}

class _SinkPageState() extends State<SinkPage> {
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The gift page leaves white status bar icons behind.
      value: .dark,
      child: Scaffold(
        backgroundColor: CustomColors.grey,
        body: RivePlayer(
          asset: Assets.satisfactory,
          artboardName: 'Awesome Sink',
          onLoaded: _onLoaded,
        ),
      ),
    );
  }

  void _onLoaded(StateMachine stateMachine) =>
      stateMachine.addEventListener(_onRiveEvent);

  void _onRiveEvent(Event event) => switch (event.name) {
    'Coupon generated event' => context.goRoute(.shop),
    String() => null,
  };
}
