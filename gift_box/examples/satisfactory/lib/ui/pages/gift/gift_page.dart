import 'package:gift_box_satisfactory/ui/pages/gift/gift_box.dart';
import 'package:gift_box_satisfactory/ui/pages/gift/gift_confetti.dart';
import 'package:gift_box_satisfactory/ui/pages/gift/gift_nfc_status.dart';
import 'package:gift_box_satisfactory/ui/resources/sizes.dart';
import 'package:material_ui/material_ui.dart';

class GiftPage extends StatelessWidget {
  const GiftPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: GiftConfetti(
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Sizes.horizontalPadding,
                    vertical: Sizes.verticalPadding,
                  ),
                  child: GiftNfcStatus(),
                ),
              ),
              Expanded(
                child: GiftBox(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
