import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/injector.dart';
import 'package:gift_keys/ui/blocs/nfc_status/nfc_status_cubit.dart';
import 'package:gift_keys/ui/i18n/translations.g.dart';
import 'package:gift_keys/ui/pages/key/key_nfc_status.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  late MockNfcStatusCubit nfcStatusCubit;

  setUp(() {
    nfcStatusCubit = MockNfcStatusCubit();
    when(nfcStatusCubit.check).thenAnswer((_) => Future<void>.value());
    Injector.instance.registerFactory<NfcStatusCubit>(() => nfcStatusCubit);
  });

  tearDown(Injector.instance.reset);

  Future<void> pumpStatus(WidgetTester tester, NfcStatusState state) async {
    whenListen(
      nfcStatusCubit,
      const Stream<NfcStatusState>.empty(),
      initialState: state,
    );
    await tester.pumpWidget(
      TranslationProvider(
        child: const MaterialApp(home: Scaffold(body: KeyNfcStatus())),
      ),
    );
  }

  Color? iconColor(WidgetTester tester) =>
      tester.widget<Icon>(find.byIcon(Icons.nfc)).color;

  testWidgets('checks NFC when shown.', (tester) async {
    await pumpStatus(tester, const NfcStatusLoadInProgress());

    expect(find.byType(IconButton), findsNothing);
    verify(nfcStatusCubit.check).called(1);
  });

  testWidgets('shows green and a hint when NFC is on.', (tester) async {
    await pumpStatus(tester, const NfcStatusLoadOnSuccess(isEnabled: true));

    expect(iconColor(tester), Colors.green);
    expect(find.byTooltip(t.pages.key.nfcStatus), findsOneWidget);
    await tester.tap(find.byType(IconButton));
    await tester.pump();

    expect(find.text(t.pages.key.nfcHintEnabled), findsOneWidget);
  });

  testWidgets('shows red and a hint when NFC is off.', (tester) async {
    await pumpStatus(tester, const NfcStatusLoadOnSuccess(isEnabled: false));

    expect(iconColor(tester), Colors.red);
    await tester.tap(find.byType(IconButton));
    await tester.pump();

    expect(find.text(t.pages.key.nfcHintDisabled), findsOneWidget);
  });

  testWidgets('shows red and an error when the check failed.', (tester) async {
    await pumpStatus(tester, const NfcStatusLoadOnFailure());

    expect(iconColor(tester), Colors.red);
    expect(find.byTooltip(t.pages.key.nfcStatus), findsOneWidget);
    await tester.tap(find.byType(IconButton));
    await tester.pump();

    expect(find.text(t.general.error), findsOneWidget);
  });

  // ignore: missing-test-assertion, verify is sufficient.
  testWidgets('checks again when the app resumes.', (tester) async {
    await pumpStatus(tester, const NfcStatusLoadOnSuccess(isEnabled: false));
    clearInteractions(nfcStatusCubit);

    tester.binding.handleAppLifecycleStateChanged(.resumed);
    await tester.pump();

    verify(nfcStatusCubit.check).called(1);
  });
}
