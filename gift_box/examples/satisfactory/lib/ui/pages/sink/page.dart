import 'package:gift_box_satisfactory/static/resources/asset.dart';
import 'package:gift_box_satisfactory/static/resources/colors.dart';
import 'package:gift_box_satisfactory/ui/router/route.dart';
import 'package:gift_box_satisfactory/ui/utils/build_context_extension.dart';
import 'package:gift_box_satisfactory/ui/widgets/rive_player.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

class SinkPage extends StatefulWidget {
  const SinkPage({super.key});

  @override
  State<SinkPage> createState() => _SinkPageState();
}

class _SinkPageState extends State<SinkPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.grey,
      body: RivePlayer(
        asset: Asset.satisfactory(),
        artboardName: 'Awesome Sink',
        onLoaded: _onLoaded,
      ),
    );
  }

  void _onLoaded(StateMachine stateMachine) =>
      stateMachine.addEventListener(_onRiveEvent);

  void _onRiveEvent(Event event) => switch (event.name) {
    'Coupon generated event' => context.goRoute(AppRoute.shop),
    String() => null,
  };
}
