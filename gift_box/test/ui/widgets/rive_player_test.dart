import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart';

import '../../utils.dart';

void main() {
  setUpAll(keepAssetsLoading);

  testWidgets('pauses the animation while the app is hidden.', (tester) async {
    await tester.pumpWidget(
      const RivePlayer(asset: 'gift.riv', artboardName: 'Gift'),
    );
    bool isPlaying() => TickerMode.valuesOf(
      tester.element(find.byType(RiveWidgetBuilder)),
    ).enabled;
    expect(isPlaying(), isTrue);

    hideApp(tester);
    // Rive asks for frames even while the app is hidden.
    tester.binding.scheduleForcedFrame();
    await tester.pump();
    expect(isPlaying(), isFalse);

    showApp(tester);
    await tester.pump();
    expect(isPlaying(), isTrue);
  });
}
